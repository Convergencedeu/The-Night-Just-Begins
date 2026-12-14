// Use the Stats menu lifecycle and back handler only for the marked tab.
public class TNJBReputationData extends PreviousMenuData {}

public abstract class TNJBReputationMenu {
  public static func TabID() -> Int32 {
    return 7412077;
  }
}

@wrapMethod(MenuDataBuilder)
public final func GetMainMenus() -> array<MenuData> {
  let tabs = wrappedMethod();
  let tab = this.GetData(EnumInt(HubMenuItems.Stats));
  if tab.identifier == EnumInt(HubMenuItems.Stats) && !tab.disabled {
    tab.identifier = TNJBReputationMenu.TabID();
    tab.parentIdentifier = EnumInt(HubMenuItems.None);
    tab.userData = new TNJBReputationData();
    tab.label = "REPUTATION";
    tab.icon = n"None";
    ArrayPush(tabs, tab);
  }
  return tabs;
}

// The vanilla label controller also looks up a localization key.
// Restore the literal title for this tab until it has a localization entry.
@wrapMethod(HubMenuLabelContentContainer)
public func SetData(const data: script_ref<MenuData>) -> Void {
  wrappedMethod(data);
  if data.identifier == TNJBReputationMenu.TabID() {
    inkTextRef.SetText(this.m_label, data.label);
  }
}

// Both callbacks can supply the last piece of state needed to mount the panel.
@addField(StatsMainGameController)
private let m_tnjbPanel: wref<inkCanvas>;

@addField(StatsMainGameController)
private let m_tnjbHidden: array<wref<inkWidget>>;

@wrapMethod(StatsMainGameController)
protected cb func OnInitialize() -> Bool {
  let result = wrappedMethod();
  this.TNJBMountReputation();
  return result;
}

@wrapMethod(StatsMainGameController)
protected cb func OnSetUserData(userData: ref<IScriptable>) -> Bool {
  let result = wrappedMethod(userData);
  this.TNJBUnmountReputation();
  this.TNJBMountReputation();
  return result;
}

@wrapMethod(StatsMainGameController)
protected cb func OnUninitialize() -> Bool {
  this.TNJBUnmountReputation();
  return wrappedMethod();
}

@addMethod(StatsMainGameController)
private final func TNJBMountReputation() -> Void {
  if !IsDefined(this.m_previousMenuData as TNJBReputationData) || !IsDefined(this.m_player) || IsDefined(this.m_tnjbPanel) {
    return;
  }
  let root = this.GetRootCompoundWidget();
  if !IsDefined(root) {
    return;
  }
  let panel = TNJBNCPDView.Build(this.m_player.GetNCPDReputation());
  let i = 0;
  while i < root.GetNumChildren() {
    let child = root.GetWidgetByIndex(i);
    if child.IsVisible() && child != inkWidgetRef.Get(this.m_buttonHintsManagerRef) {
      ArrayPush(this.m_tnjbHidden, child);
      child.SetVisible(false);
    }
    i += 1;
  }
  panel.Reparent(root);
  this.m_tnjbPanel = panel;
}

@addMethod(StatsMainGameController)
private final func TNJBUnmountReputation() -> Void {
  if IsDefined(this.m_tnjbPanel) {
    this.GetRootCompoundWidget().RemoveChild(this.m_tnjbPanel);
    this.m_tnjbPanel = null;
  }
  for child in this.m_tnjbHidden {
    if IsDefined(child) {
      child.SetVisible(true);
    }
  }
  ArrayClear(this.m_tnjbHidden);
}

public abstract class TNJBNCPDView {
  private static func Signed(value: Int32) -> String {
    return value > 0 ? "+" + ToString(value) : ToString(value);
  }

  private static func Status(value: Int32) -> String {
    if value <= NCPDConfig.HostileThreshold() { return "HOSTILE"; }
    if value <= NCPDConfig.CautiousThreshold() { return "CAUTIOUS"; }
    if value >= NCPDConfig.FriendlyThreshold() { return "FRIENDLY"; }
    return "NEUTRAL";
  }

  private static func Rect(parent: ref<inkCanvas>, x: Float, y: Float, w: Float, h: Float, color: HDRColor) -> Void {
    let box = new inkRectangle();
    box.SetAnchor(inkEAnchor.TopLeft);
    box.SetAnchorPoint(0.0, 0.0);
    box.SetMargin(x, y, 0.0, 0.0);
    box.SetSize(w, h);
    box.SetTintColor(color);
    box.Reparent(parent);
  }

  private static func Text(parent: ref<inkCanvas>, text: String, x: Float, y: Float, width: Float,
      size: Int32, color: HDRColor, opt align: textHorizontalAlignment) -> Void {
    let label = new inkText();
    label.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    label.SetFontStyle(n"Semi-Bold");
    label.SetFontSize(size);
    label.SetAnchor(inkEAnchor.TopLeft);
    label.SetAnchorPoint(0.0, 0.0);
    label.SetMargin(x, y, 0.0, 0.0);
    label.SetSize(width, Cast<Float>(size) * 1.4);
    label.SetHorizontalAlignment(align);
    label.SetVerticalAlignment(textVerticalAlignment.Center);
    label.SetTintColor(color);
    label.SetText(text);
    label.Reparent(parent);
  }

  public static func Build(value: Int32) -> ref<inkCanvas> {
    let panel = new inkCanvas();
    panel.SetName(n"TNJB_NCPD");
    panel.SetSize(1440.0, 520.0);
    panel.SetAnchor(inkEAnchor.Centered);
    panel.SetAnchorPoint(0.5, 0.5);
    panel.SetHAlign(inkEHorizontalAlign.Center);
    panel.SetVAlign(inkEVerticalAlign.Center);

    let red = new HDRColor(1.0, 0.13, 0.14, 1.0);
    let cyan = new HDRColor(0.08, 0.87, 1.0, 1.0);
    let white = new HDRColor(0.87, 0.95, 1.0, 1.0);
    let muted = new HDRColor(0.46, 0.59, 0.66, 1.0);
    let accent = value < 0 ? red : cyan;
    let statusColor = white;
    if value <= NCPDConfig.HostileThreshold() {
      statusColor = red;
    } else if value <= NCPDConfig.CautiousThreshold() {
      statusColor = new HDRColor(1.0, 0.56, 0.08, 1.0);
    } else if value >= NCPDConfig.FriendlyThreshold() {
      statusColor = cyan;
    }

    TNJBNCPDView.Rect(panel, 0.0, 0.0, 1440.0, 520.0, new HDRColor(0.016, 0.027, 0.044, 0.96));
    TNJBNCPDView.Rect(panel, 0.0, 0.0, 1440.0, 3.0, red);
    TNJBNCPDView.Rect(panel, 0.0, 0.0, 12.0, 92.0, red);
    TNJBNCPDView.Text(panel, "FACTION REPUTATION", 80.0, 25.0, 800.0, 36, red);
    TNJBNCPDView.Rect(panel, 80.0, 92.0, 1280.0, 2.0, new HDRColor(0.30, 0.12, 0.14, 1.0));
    TNJBNCPDView.Text(panel, "NCPD", 76.0, 102.0, 800.0, 112, white);
    TNJBNCPDView.Text(panel, "NIGHT CITY POLICE DEPARTMENT", 80.0, 250.0, 900.0, 36, muted);
    TNJBNCPDView.Text(panel, TNJBNCPDView.Signed(value), 920.0, 102.0, 440.0, 112, accent, textHorizontalAlignment.Right);
    TNJBNCPDView.Text(panel, TNJBNCPDView.Status(value), 960.0, 250.0, 400.0, 36, statusColor, textHorizontalAlignment.Right);

    // Diverging scale: only the distance between zero and the score is filled.
    let low = NCPDConfig.MinRep();
    let high = NCPDConfig.MaxRep();
    // Center the tick over the existing Raj 34 digit and keep both track ends fixed.
    let zero = 669.0;
    let scale = value < 0
      ? (zero - 80.0) / Cast<Float>(Max(1, -low))
      : (1360.0 - zero) / Cast<Float>(Max(1, high));
    let score = zero + Cast<Float>(Clamp(value, low, high)) * scale;
    TNJBNCPDView.Rect(panel, 80.0, 360.0, 1280.0, 16.0, new HDRColor(0.10, 0.16, 0.20, 1.0));
    if value != 0 {
      TNJBNCPDView.Rect(panel, MinF(zero, score), 360.0, AbsF(score - zero), 16.0, accent);
    }
    TNJBNCPDView.Rect(panel, zero - 2.0, 348.0, 4.0, 40.0, white);
    TNJBNCPDView.Rect(panel, score - 5.0, 342.0, 10.0, 52.0, accent);
    TNJBNCPDView.Text(panel, ToString(low), 80.0, 408.0, 220.0, 34, muted);
    TNJBNCPDView.Text(panel, "0", zero - 9.0, 408.0, 18.0, 34, white, textHorizontalAlignment.Center);
    TNJBNCPDView.Text(panel, TNJBNCPDView.Signed(high), 1140.0, 408.0, 220.0, 34, muted, textHorizontalAlignment.Right);
    return panel;
  }
}
