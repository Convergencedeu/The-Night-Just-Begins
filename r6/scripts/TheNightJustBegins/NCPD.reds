// fields

@addField(PlayerPuppetPS)
public persistent let m_ncpdReputation: Int32;

@addField(SenseComponent)
private let m_ncpdMult: Float;

// methods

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
    let oldRep = this.GetNCPDReputation();
    this.GetPS().SetNCPDReputation(value);
    let newRep = this.GetNCPDReputation();
    if oldRep != newRep {
        this.ShowReputationChange("NCPD", oldRep, newRep);
    }
}

// wrapping methods

@wrapMethod(SenseComponent)
public final func ReevaluateDetectionOverwrite(
  target: wref<GameObject>,
  opt isVisible: Bool
) -> Bool {
  if IsDefined(target) && target.IsPlayer() {
    let owner = this.GetOwnerPuppet();

    if IsDefined(owner) && owner.IsPrevention() {
      let player = target as PlayerPuppet;

      if IsDefined(player) {
        let result = wrappedMethod(target, isVisible);
        let id = target.GetEntityID();
        
        if player.GetNCPDReputation() >= NCPDConfig.FriendlyThreshold() {
        this.SetDetectionOverwrite(id);
        this.SetDetectionAttitudeOverwrite(n"player");
        this.ResetDetection(id);

        return false;
        }

        if player.GetNCPDReputation() <= NCPDConfig.CautiousThreshold() {
          let mult = 1.0 + Cast<Float> (-player.GetNCPDReputation()) / 10.0;
          this.SetDetectionMultiplier(id, mult);
          this.m_ncpdMult = mult;
        } else if this.m_ncpdMult > 0.0 {
          if this.GetDetectionMultiplier(id) == this.m_ncpdMult {
            this.SetDetectionMultiplier(id, 1.0);
          }
          this.m_ncpdMult = 0.0;
        }
        
        if player.GetNCPDReputation() <= NCPDConfig.HostileThreshold() {
          let mult = 1.0 + Cast<Float> (-player.GetNCPDReputation()) / 10.0;
          this.SetDetectionMultiplier(id, mult);
          this.m_ncpdMult = mult;
          GameObject.ChangeAttitudeToHostile(owner, target);
        }

        return result;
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
      let newRep = Max(player.GetNCPDReputation() - loss, NCPDConfig.MinRep());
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
      let newRep = Min(player.GetNCPDReputation() + gain, NCPDConfig.MaxRep());
      player.SetNCPDReputation(newRep);
    }
  }
}