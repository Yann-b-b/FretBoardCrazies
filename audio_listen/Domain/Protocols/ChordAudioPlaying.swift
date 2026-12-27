protocol ChordAudioPlaying: AnyObject {
    func prepare() throws
    func play(midiNumbers: [Int])
    func click(accented: Bool)
    func stop()
}
