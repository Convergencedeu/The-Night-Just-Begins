public abstract class NCPDConfig {
    public static func MaxRep() -> Int32 { return 100; }
    public static func MinRep() -> Int32 { return -100; }
    public static func MaxWantedLevel() -> Int32 { return 5; }
    public static func MinWantedLevel() -> Int32 { return 0; }
    public static func HostileThreshold() -> Int32 { return -50; }
    public static func CautiousThreshold() -> Int32 { return -25; }
    public static func FriendlyThreshold() -> Int32 { return 50; }
}