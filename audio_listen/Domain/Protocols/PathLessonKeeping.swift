protocol PathLessonKeeping {
    func seenIDs() -> Set<String>
    func markSeen(_ id: String)
}
