# Broche

Broche is an Auto Layout library for iOS, tvOS and macOS, based on [SnapKit](https://github.com/SnapKit/SnapKit). A *broche de presión* is a snap fastener in Spanish.

Broche is a separate project. The SnapKit team does not maintain or endorse it. Report Broche problems here, not to SnapKit.

The Swift module is still named `SnapKit`, so `import SnapKit` and existing layout code keep working. One app cannot link Broche and the original SnapKit at the same time.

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

## Credits

SnapKit was created by Robert Payne ([@robertjpayne](https://github.com/robertjpayne)) and [many contributors](https://github.com/SnapKit/SnapKit/graphs/contributors). Broche starts from their code and keeps their Git history.

## License

Broche is released under the MIT license, the same license as SnapKit. See [LICENSE](LICENSE).
