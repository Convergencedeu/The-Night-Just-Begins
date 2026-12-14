// A hostile reputation raises the initial wanted level, never the rate of escalation.
public abstract class TNJBWantedLevel {
  public static func WantedRepStep() -> Int32 {
    return 15;
  }

  public static func InitialWantedLevel(reputation: Int32) -> Int32 {
    if reputation > NCPDConfig.HostileThreshold() {
      return 1;
    }
    let deficit = NCPDConfig.HostileThreshold() - Max(reputation, NCPDConfig.MinRep());
    let level = 2 + deficit / Max(1, TNJBWantedLevel.WantedRepStep());
    let ceiling = Clamp(NCPDConfig.MaxWantedLevel(), 1, 5);
    return Clamp(level, Clamp(NCPDConfig.MinWantedLevel(), 1, ceiling), ceiling);
  }
}

@wrapMethod(PreventionSystem)
private final func ChangeHeatStage(newHeatStage: EPreventionHeatStage, heatChangeReason: String) -> Void {
  if Equals(this.m_heatStage, EPreventionHeatStage.Heat_0)
    && Equals(newHeatStage, EPreventionHeatStage.Heat_1)
    && NotEquals(heatChangeReason, "QuestEvent")
    && NotEquals(heatChangeReason, "DEBUG")
    && IsDefined(this.m_player) {
    let level = TNJBWantedLevel.InitialWantedLevel(this.m_player.GetNCPDReputation());
    if level > 1 {
      // Vanilla normally sets this timestamp only when entering Heat_1.
      this.m_firstStarTimeStamp = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance()));
      newHeatStage = IntToEPreventionHeatStage(level);
    }
  }
  // Keep the game's own mission limits, UI and chase handling.
  wrappedMethod(newHeatStage, heatChangeReason);
}
