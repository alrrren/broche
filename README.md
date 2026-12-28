# Broche

Broche is an Auto Layout library for iOS, tvOS and macOS, based on [SnapKit](https://github.com/SnapKit/SnapKit). A *broche de presión* is a snap fastener in Spanish.

Broche is a separate project. The SnapKit team does not maintain or endorse it. Report Broche problems here, not to SnapKit.

The Swift module is still named `SnapKit`, so `import SnapKit` and existing layout code keep working. One app cannot link Broche and the original SnapKit at the same time.

## Differences from SnapKit 6.0.0

- The library builds in Swift 6 mode and runs on the main actor. Layout code that can run off the main thread is a compile error.
- `updateConstraints` can change a priority or a multiplier, and can add a constraint that does not exist yet. SnapKit stops the app with a fatal error in these cases. A request without a priority is `.required`, as in `makeConstraints`.
- `updateConstraints` can point an attribute at another view, for example from `equalToSuperview()` to `equalTo(header.snp.bottom)`. The new constraint takes the place of the old one when both use `equalTo` and the same priority. A ratio between the width and height of the view itself stays. Other new requests are added. SnapKit stops the app.
- `multipliedBy(1 / 3)` and `dividedBy(4 / 3)` read the literals as a fraction. SnapKit divides them as integers, which gives 0 and 1.
- `updateConstraints` installs the constraints it asks for again after a view leaves its superview and comes back. SnapKit leaves them inactive.
- The `.constraint` that you save in `updateConstraints` controls the installed constraint. In SnapKit it has no effect.
- `updateConstraints` and `description` are safe after a view that an old constraint refers to is gone. SnapKit can crash.
- `update(priority:)` works from and to `.required`. SnapKit ignores the change.
- `edges` with `NSDirectionalEdgeInsets` follows the direction of the view when the constraint is made or updated. SnapKit always assumes left to right unless you set `ConstraintConfig.interfaceLayoutDirection`. The same applies to `center` and `centerX`.
- `firstBaseline` works on macOS. SnapKit makes no constraint for it.
- The label of a layout guide appears in constraint descriptions.
- The deprecated `updatePriorityHigh()`, `updatePriorityMedium()` and `updatePriorityLow()` change the priority. SnapKit stops the app.

## Requirements

- iOS 14.0+ / macOS 12.0+ / tvOS 14.0+
- Xcode 26.0+

## Installation

Add Broche to the dependencies of your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/alrrren/broche", branch: "main")
]
```

Then add the `SnapKit` product to your target:

```swift
.product(name: "SnapKit", package: "broche")
```

## Usage

### Quick Start

```swift
import SnapKit

class MyViewController: UIViewController {

    lazy var box = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.addSubview(box)
        box.backgroundColor = .green
        box.snp.makeConstraints { (make) -> Void in
           make.width.height.equalTo(50)
           make.center.equalTo(self.view)
        }
    }

}
```

The [SnapKit documentation](https://snapkit.github.io/SnapKit/docs/) describes the rest of the syntax.

### Safe Area, Margins and Corners

`equalToSuperview` takes an area of the superview. On iOS 26 and later, the area can also avoid rounded corners and the window controls of iPad:

```swift
header.snp.makeConstraints { make in
    make.top.horizontalEdges.equalToSuperview(.margins(avoidingCorners: .horizontal))
}
list.snp.makeConstraints { make in
    make.edges.equalToSuperview(.safeArea())
}
```

The areas are `.safeArea`, `.margins` and `.readableContent` (not on macOS). Before iOS 26, `avoidingCorners` has no effect.

Use a closure for the areas that only exist on newer systems, for example the side bar of iPhone Duo on iOS 27.1:

```swift
make.edges.equalToSuperview { $0.layoutGuide(for: .bar(onEdge: .trailing, extent: 44)) }
```

### Automatic Updates on iOS 26

UIKit runs `updateConstraints()` of a view again when an `@Observable` value that it reads changes. This also works for values that you read inside `snp.updateConstraints`:

```swift
override func updateConstraints() {
    card.snp.updateConstraints { make in
        make.height.equalTo(model.cardHeight)
    }
    super.updateConstraints()
}
```

With `UIView.animate(options: .flushUpdates)`, constraint changes inside the block animate without `layoutIfNeeded()`. Changes before the block do not animate.

## Credits

SnapKit was created by Robert Payne ([@robertjpayne](https://github.com/robertjpayne)) and [many contributors](https://github.com/SnapKit/SnapKit/graphs/contributors). Broche starts from their code and keeps their Git history.

## License

Broche is released under the MIT license, the same license as SnapKit. See [LICENSE](LICENSE).
