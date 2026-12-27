import SwiftUI

struct ProgressionEditorView: View {
    let instrument: Instrument
    let store: SavedProgressionStore

    @StateObject private var session: BackingTrackSession
    @EnvironmentObject private var notation: NotationSettings
    @EnvironmentObject private var subscription: SubscriptionState
    @State private var draft = ProgressionDraft(key: Key(tonic: .c, mode: .major), steps: CommonProgressions.major[0].steps)
    @State private var savedID: UUID?
    @State private var saved: [SavedProgression] = []
    @State private var addsSevenths = false
    @State private var isShowingProCard = false
    @State private var isShowingPaywall = false
    @State private var problem: String?
    @State private var hasOpened = false

    private static let chordKindChoiceWidth: CGFloat = 210
    private static let proCardSize = CGSize(width: 300, height: 132)

    init(instrument: Instrument, store: SavedProgressionStore, session: BackingTrackSession) {
        self.instrument = instrument
        self.store = store
        _session = StateObject(wrappedValue: session)
    }

    private var shownIndex: Int? { session.position?.chordIndex ?? draft.selectedIndex }
    private var keyChords: [ProgressionStep] { addsSevenths ? KeyChords.sevenths(in: draft.key.mode) : KeyChords.triads(in: draft.key.mode) }

    private func drawing(of step: ProgressionStep) -> ChordDrawing? {
        step.chord(in: draft.key).map {
            ChordDrawing.preferred(root: $0.root, quality: $0.quality, instrument: instrument, style: notation.style)
        }
    }

    private var shownDrawing: ChordDrawing? {
        shownIndex.flatMap { draft.steps.indices.contains($0) ? drawing(of: draft.steps[$0]) : nil }
    }

    private var boardSummary: String {
        guard let shownIndex, draft.chordNames.indices.contains(shownIndex) else { return "No chord yet" }
        return draft.chordNames[shownIndex]
    }

    var body: some View {
        ToolboxScreen(title: "Progression") {
            KeyMenuChip(key: keyBinding)
            savedMenu
            ToolboxIconButton(systemImage: "square.and.arrow.down", label: "Save", action: save)
            Button(action: togglePlayback) {
                Label(session.isPlaying ? "Stop" : "Play", systemImage: session.isPlaying ? "stop.fill" : "play.fill")
            }
            .buttonStyle(.sticker)
            .disabled(draft.steps.isEmpty)
        } content: {
            timelineRow
            addRow
            ToolboxBoardView(
                instrument: instrument,
                dots: shownDrawing?.dots ?? [],
                mutedStrings: shownDrawing?.mutedStrings ?? [],
                spokenSummary: boardSummary
            )
            .overlay {
                if isShowingProCard { proCard }
            }
            if let shownProblem = problem ?? session.audioProblem {
                ToolboxProblemLine(text: shownProblem)
            }
        }
        .paywall(isPresented: $isShowingPaywall)
        .onAppear(perform: openFirstSaved)
        .onChange(of: subscription.isSubscribed) { _, isSubscribed in
            if isSubscribed { isShowingProCard = false }
        }
        .onDisappear { session.stop() }
    }

    private var keyBinding: Binding<Key> {
        Binding(get: { draft.key }, set: { newKey in edit { $0.key = newKey } })
    }

    private var timelineRow: some View {
        HStack(spacing: Spacing.small) {
            ScrollView(.horizontal) {
                HStack(spacing: Spacing.small) {
                    if draft.steps.isEmpty {
                        ToolboxCaption(text: "Add a chord below, or tap Suggest one.")
                    }
                    ForEach(Array(draft.chordNames.enumerated()), id: \.offset) { index, name in
                        Button {
                            select(index)
                        } label: {
                            ChordChip(name: name, emphasis: emphasis(at: index))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Chord \(index + 1), \(name)")
                        .accessibilityAddTraits(index == shownIndex ? .isSelected : [])
                    }
                }
                .padding(.vertical, Sizing.cutDepth)
            }
            .scrollIndicators(.hidden)
            ToolboxIconButton(systemImage: "arrow.left", label: "Move earlier") { edit { $0.moveSelected(by: -1) } }
                .disabled(!draft.canMoveSelectedEarlier)
            ToolboxIconButton(systemImage: "arrow.right", label: "Move later") { edit { $0.moveSelected(by: 1) } }
                .disabled(!draft.canMoveSelectedLater)
            ToolboxIconButton(systemImage: "trash", label: "Remove chord") { edit { $0.removeSelected() } }
                .disabled(draft.selectedIndex == nil)
            Button("Suggest one") {
                edit { $0.replaceSteps(with: CommonProgressions.suggestion(after: $0.steps, in: $0.key.mode).steps) }
            }
            .buttonStyle(.sticker(.quiet))
        }
    }

    private var addRow: some View {
        HStack(spacing: Spacing.small) {
            Text("Add")
                .eyebrowStyle()
            ScrollView(.horizontal) {
                HStack(spacing: Spacing.small) {
                    ForEach(keyChords, id: \.self) { step in
                        let name = ChordNaming.displayName(step: step, tonic: draft.key.tonic)
                        Button {
                            edit { $0.add(step) }
                        } label: {
                            ChordChip(name: name, emphasis: .plain)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Add \(name)")
                    }
                }
                .padding(.vertical, Sizing.cutDepth)
            }
            .scrollIndicators(.hidden)
            .disabled(draft.isFull)
            ChoiceChips(
                options: [ChoiceChips.Option(value: false, title: "Triads"), ChoiceChips.Option(value: true, title: "Sevenths")],
                selection: $addsSevenths
            )
            .frame(width: Self.chordKindChoiceWidth)
        }
    }

    private var savedMenu: some View {
        Menu {
            ForEach(saved) { progression in
                Button(progression.name) { open(progression) }
            }
            Divider()
            Button("New progression", systemImage: "plus") {
                savedID = nil
                edit { $0.replaceSteps(with: []) }
            }
            if let savedID {
                Button("Delete this one", systemImage: "trash", role: .destructive) { delete(savedID) }
            }
        } label: {
            SetupChip(title: "Saved", value: "\(saved.count)")
        }
        .buttonStyle(.plain)
    }

    private var proCard: some View {
        CoachCard(
            title: "Save more progressions",
            isLocked: true,
            lockedLabel: "Save more progressions",
            onUnlock: { isShowingPaywall = true },
            content: {
                Text("One progression is saved free. Pro keeps as many as you like.")
                    .font(Typeface.body)
                    .foregroundStyle(Palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        )
        .frame(width: Self.proCardSize.width, height: Self.proCardSize.height)
    }

    private func emphasis(at index: Int) -> ChordChip.Emphasis {
        guard index == shownIndex else { return .plain }
        return session.isPlaying ? .sounding : .selected
    }

    private func edit(_ change: (inout ProgressionDraft) -> Void) {
        session.stop()
        problem = nil
        isShowingProCard = false
        change(&draft)
    }

    private func select(_ index: Int) {
        edit { $0.select(index) }
        if let drawing = drawing(of: draft.steps[index]) {
            session.audition(drawing.midiNumbers)
        }
    }

    private func togglePlayback() {
        if session.isPlaying {
            session.stop()
        } else {
            session.clickEnabled = false
            session.start(chords: draft.steps.compactMap { drawing(of: $0)?.midiNumbers })
        }
    }

    private func openFirstSaved() {
        reloadSaved()
        guard !hasOpened else { return }
        hasOpened = true
        if let first = saved.first {
            open(first)
        }
    }

    private func open(_ progression: SavedProgression) {
        session.stop()
        isShowingProCard = false
        savedID = progression.id
        draft = ProgressionDraft(key: progression.key, steps: progression.steps)
    }

    private func reloadSaved() {
        do {
            saved = try store.load()
        } catch {
            problem = "Saved progressions could not be read: \(error.localizedDescription)"
        }
    }

    private func save() {
        let progression = SavedProgression(id: savedID ?? UUID(), key: draft.key, steps: draft.steps)
        do {
            try store.save(progression, isPro: subscription.isSubscribed)
            savedID = progression.id
            problem = nil
            reloadSaved()
        } catch SavedProgressionError.proRequired {
            isShowingProCard = true
        } catch SavedProgressionError.nothingToSave {
            problem = "Add a chord before saving."
        } catch {
            problem = "The progression could not be saved: \(error.localizedDescription)"
        }
    }

    private func delete(_ id: UUID) {
        do {
            try store.delete(id: id)
            savedID = nil
            isShowingProCard = false
            reloadSaved()
        } catch {
            problem = "The progression could not be deleted: \(error.localizedDescription)"
        }
    }
}
