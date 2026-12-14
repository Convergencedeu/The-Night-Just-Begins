// CET: Game.GetPlayer():ShowReputationNotification("NCPD", 25)
@addMethod(PlayerPuppet)
public func ShowReputationNotification(faction: String, reputation: Int32) -> Void {
  let message = faction + " | Reputation: " + ToString(reputation);
  this.SetWarningMessage(message, SimpleMessageType.Neutral);
}

// CET: Game.GetPlayer():ShowReputationChange("NCPD", 20, 25)
@addMethod(PlayerPuppet)
public func ShowReputationChange(faction: String, oldRep: Int32, newRep: Int32) -> Void {
  let delta = newRep - oldRep;
  let sign = delta > 0 ? "+" : "";
  let message = faction + " | Reputation: " + sign + ToString(delta) + " (" + ToString(newRep) + ")";
  this.SetWarningMessage(message, SimpleMessageType.Neutral);
}
