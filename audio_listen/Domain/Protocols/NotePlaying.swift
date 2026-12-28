protocol NotePlaying: AnyObject {
    func prepare()
    func play(_ note: Note, on instrument: Instrument)
    func stop()
}
