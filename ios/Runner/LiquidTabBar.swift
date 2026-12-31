import Flutter
import UIKit

final class LiquidTabBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier id: Int64, arguments args: Any?) -> FlutterPlatformView {
    LiquidTabBar(frame: frame, id: id, messenger: messenger, configuration: args)
  }
}

private final class LiquidTabBar: NSObject, FlutterPlatformView {
  private let glass: UIVisualEffectView
  private let channel: FlutterMethodChannel
  private var buttons: [UIButton] = []

  init(frame: CGRect, id: Int64, messenger: FlutterBinaryMessenger, configuration: Any?) {
    if #available(iOS 26.0, *) {
      let effect = UIGlassEffect(style: .regular)
      effect.isInteractive = true
      glass = UIVisualEffectView(effect: effect)
    } else {
      glass = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterial))
    }
    channel = FlutterMethodChannel(name: "qubrix/liquid_tabs/\(id)", binaryMessenger: messenger)
    super.init()
    glass.frame = frame
    glass.layer.cornerRadius = 30
    glass.layer.cornerCurve = .continuous
    glass.clipsToBounds = true

    let row = UIStackView()
    row.distribution = .fillEqually
    row.translatesAutoresizingMaskIntoConstraints = false
    glass.contentView.addSubview(row)
    NSLayoutConstraint.activate([
      row.leadingAnchor.constraint(equalTo: glass.contentView.leadingAnchor, constant: 4),
      row.trailingAnchor.constraint(equalTo: glass.contentView.trailingAnchor, constant: -4),
      row.topAnchor.constraint(equalTo: glass.contentView.topAnchor, constant: 4),
      row.bottomAnchor.constraint(equalTo: glass.contentView.bottomAnchor, constant: -4)
    ])

    for (title, symbol) in [("Yaratish","square.and.pencil"), ("Skaner","viewfinder"), ("Saqlangan","bookmark")] {
      let button = UIButton(type: .custom)
      button.tag = buttons.count
      button.accessibilityLabel = title
      button.layer.cornerRadius = 26
      button.addTarget(self, action: #selector(selectTab(_:)), for: .touchUpInside)
      let label = UILabel()
      label.text = title
      label.font = .systemFont(ofSize: 11, weight: .medium)
      let icon = UIImageView(image: UIImage(systemName: symbol))
      icon.contentMode = .scaleAspectFit
      let stack = UIStackView(arrangedSubviews: [icon, label])
      stack.axis = .vertical
      stack.alignment = .center
      stack.spacing = 2
      stack.isUserInteractionEnabled = false
      stack.translatesAutoresizingMaskIntoConstraints = false
      button.addSubview(stack)
      NSLayoutConstraint.activate([
        stack.centerXAnchor.constraint(equalTo: button.centerXAnchor),
        stack.centerYAnchor.constraint(equalTo: button.centerYAnchor),
        icon.heightAnchor.constraint(equalToConstant: 21)
      ])
      buttons.append(button)
      labels.append(label)
      row.addArrangedSubview(button)
    }

    update(configuration)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "update" else { result(FlutterMethodNotImplemented); return }
      self?.update(call.arguments)
      result(nil)
    }
  }

  private var labels: [UILabel] = []

  private func update(_ configuration: Any?) {
    guard let args = configuration as? [String: NSNumber],
          let index = args["index"]?.intValue, let rgb = args["tint"]?.uint32Value else { return }
    let accent = UIColor(red: CGFloat((rgb >> 16) & 255) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                         blue: CGFloat(rgb & 255) / 255, alpha: 1)
    for (i, button) in buttons.enumerated() {
      let selected = i == index
      button.accessibilityTraits = selected ? [.button, .selected] : .button
      button.tintColor = selected ? accent : .secondaryLabel
      labels[i].textColor = button.tintColor
      button.backgroundColor = selected ? accent.withAlphaComponent(0.14) : .clear
    }
  }

  @objc private func selectTab(_ sender: UIButton) {
    channel.invokeMethod("select", arguments: sender.tag)
  }

  func view() -> UIView { glass }

  deinit { channel.setMethodCallHandler(nil) }
}
