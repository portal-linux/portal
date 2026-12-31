// a throwaway ed25519 key pair made once with `minisign -G -W`, its secret half
// discarded. saved rather than generated per run because `minisign -G` makes a
// different kind of key in minisign 2.x.
enum MinisignFixture {
    static let publicKey = "RWQtrmKDvtsc04Qw324XIzpUpVYRmmn5joJ4Xa30bRMCmlZ6rpv7OXAx"

    // the signature covers these exact bytes, without a trailing newline.
    static let payload = "portal minisign test payload"

    static let signature = """
        untrusted comment: portal test fixture
        RUQtrmKDvtsc05QK2Z27OyNRfJTpGG3ej/6y9kZ276yIcRzRdz5/NERcdQ4OMofu+MivmvAh06rLjH7hAIlRpPXTwMOLAacXQgo=
        trusted comment: portal test fixture
        R8+5ZiEGdMIUAd8nNsz6n9htRfqYExPS8bbvSPysxUyTvlsvfYfntHMK1Q+kSo752/HvN7Hc5Kr+aucvMxqlDQ==

        """
}
