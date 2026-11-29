@addField(PlayerPuppetPS)
public persistent let m_ncpdReputation: Int32;

@addMethod(PlayerPuppetPS)
public func GetNCPDReputation() -> Int32 {
  return this.m_ncpdReputation;
}

@addMethod(PlayerPuppetPS)
public func SetNCPDReputation(value: Int32) -> Void {
  this.m_ncpdReputation = value;
}

@addMethod(PlayerPuppet)
public func GetNCPDReputation() -> Int32 {
    return this.GetPS().GetNCPDReputation();
}

@addMethod(PlayerPuppet)
public func SetNCPDReputation(value: Int32) -> Void {
    this.GetPS().SetNCPDReputation(value);
}

@wrapMethod(SenseComponent)
public final func ReevaluateDetectionOverwrite(
  target: wref<GameObject>,
  opt isVisible: Bool
) -> Bool {
  if IsDefined(target) && target.IsPlayer() {
    let owner = this.GetOwnerPuppet();

    if IsDefined(owner) && owner.IsPrevention() {
      let player = target as PlayerPuppet;

      if IsDefined(player) && player.GetNCPDReputation() >= 50 {
        this.SetDetectionOverwrite(target.GetEntityID());
        this.SetDetectionAttitudeOverwrite(n"player");
        this.ResetDetection(target.GetEntityID());

        return false;
      }

      if IsDefined(player) && player.GetNCPDReputation() <= -50 {
        GameObject.ChangeAttitudeToHostile(owner, target);
      }
    }
  }

  return wrappedMethod(target, isVisible);
}

@wrapMethod(ScriptedPuppet)
protected cb func OnKillRewardEvent(evt: ref<KillRewardEvent>) -> Bool {
  let player = this as PlayerPuppet;
  if IsDefined(player) && IsDefined(evt.victim) {
    let victim = evt.victim as ScriptedPuppet;
    if IsDefined(victim) && victim.IsPrevention() {


      let loss = Equals(evt.killType, gameKillType.Normal) ? 5 : 1;
      let newRep = Max(player.GetNCPDReputation() - loss, -100);
      player.SetNCPDReputation(newRep);
    }
  }

  return wrappedMethod(evt);
}

@wrapMethod(RPGManager)
public final static func GiveReward(
  gi: GameInstance,
  rewardID: TweakDBID,
  amount: Int32,
  opt target: StatsObjectID,
  opt moneyMultiplier: Float
) -> Void {
  wrappedMethod(gi, rewardID, amount, target, moneyMultiplier);

  let rewardRecord = TweakDBInterface.GetRewardBaseRecord(rewardID);
  if !IsDefined(rewardRecord) {
    return;
  }

  if StrBeginsWith(StrLower(rewardRecord.Name()), "ma_") {
    let player = GameInstance.GetPlayerSystem(gi).GetLocalPlayerControlledGameObject() as PlayerPuppet;
    if IsDefined(player) {
      let gain = RandRange(1, 6);
      let newRep = Min(player.GetNCPDReputation() + gain, 100);
      player.SetNCPDReputation(newRep);
    }
  }
}
