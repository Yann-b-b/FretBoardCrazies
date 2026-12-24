import SwiftUI

struct InstrumentPicker: View {
    @Binding var selectedId: String

    var body: some View {
        ChoiceChips(
            options: Instruments.all.map { ChoiceChips.Option(value: $0.id, title: $0.name) },
            selection: $selectedId
        )
    }
}
