#if canImport(UIKit)
import UIKit
typealias View = UIView
extension View {
    func layoutSubtree() {
        self.setNeedsLayout()
        self.layoutIfNeeded()
    }
    
    var snp_constraints: [AnyObject] {
        return self.constraints
            .filter { $0 is LayoutConstraint }
            .filter { $0.isActive }
    }
}
#else
import AppKit
typealias View = NSView
extension View {
    func layoutSubtree() {
        self.needsLayout = true
        self.layoutSubtreeIfNeeded()
    }
    
    var snp_constraints: [AnyObject] {
        return self.constraints
            .filter { $0 is LayoutConstraint }
            .filter { $0.isActive }
    }
}
#endif

import XCTest
@testable import SnapKit

@MainActor
class SnapKitTests: XCTestCase {
    
    let container = View()
    
    override func setUp() {
        super.setUp()
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    func testMakeConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        v1.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(v2.snp.top).offset(50)
            make.left.equalTo(v2.snp.top).offset(50)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints installed")
        
        v2.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(v1)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 6, "Should have 6 constraints installed")
        
    }

    func testHorizontalVerticalEdges() {
        let v1 = View()
        self.container.addSubview(v1)

        v1.snp.makeConstraints { (make) -> Void in
            make.verticalEdges.equalToSuperview()
            make.horizontalEdges.equalToSuperview()
            return
        }

        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints installed")

        XCTAssertTrue(container.constraints.count == 4)
        XCTAssertTrue(container.constraints.allSatisfy { $0.firstItem === v1 && $0.secondItem === v1.superview })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .left && $0.secondAttribute == .left })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .right && $0.secondAttribute == .right })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .top && $0.secondAttribute == .top })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .bottom && $0.secondAttribute == .bottom })
    }

    func testHorizontalVerticalDirectionalEdges() {
        let v1 = View()
        self.container.addSubview(v1)

        v1.snp.makeConstraints { (make) -> Void in
            make.directionalVerticalEdges.equalToSuperview()
            make.directionalHorizontalEdges.equalToSuperview()
            return
        }

        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints installed")

        XCTAssertTrue(container.constraints.count == 4)
        XCTAssertTrue(container.constraints.allSatisfy { $0.firstItem === v1 && $0.secondItem === v1.superview })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .leading && $0.secondAttribute == .leading })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .trailing && $0.secondAttribute == .trailing })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .top && $0.secondAttribute == .top })
        XCTAssertNotNil(container.constraints.first { $0.firstAttribute == .bottom && $0.secondAttribute == .bottom })
    }
    
    func testGuideMakeConstraints() {
        guard #available(iOS 9.0, OSX 10.11, *) else { return }
        let v1 = View()

        let g1 = ConstraintLayoutGuide()
        self.container.addSubview(v1)
        self.container.addLayoutGuide(g1)
            
        v1.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(g1).offset(50)
            make.left.equalTo(g1.snp.top).offset(50)
            return
        }
            
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints installed")
        
        g1.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(v1)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 6, "Should have 6 constraints installed")
    }
    
    func testMakeImpliedSuperviewConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        v1.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(50.0)
            make.left.equalTo(50.0)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints installed")
        
        v2.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(v1)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 6, "Should have 6 constraints installed")
    }
    
    func testUpdateConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        v1.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(v2.snp.top).offset(50)
            make.left.equalTo(v2.snp.top).offset(50)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints installed")
        
        v1.snp.updateConstraints { (make) -> Void in
            make.top.equalTo(v2.snp.top).offset(15)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should still have 2 constraints installed")
        
    }
    
    func testUpdateConstraintsChangesPriority() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.equalTo(50).priority(.high)
        }
        
        view.snp.updateConstraints { make in
            make.width.equalTo(60).priority(.low)
        }
        
        let constraints = view.snp_constraints as! [NSLayoutConstraint]
        XCTAssertEqual(constraints.map(\.constant), [60])
        XCTAssertEqual(constraints.map(\.priority.rawValue), [ConstraintPriority.low.value])
    }
    
    func testUpdateConstraintsChangesMultiplier() {
        self.container.frame = CGRect(x: 0, y: 0, width: 300, height: 100)
        let view = View()
        self.container.addSubview(view)
        var width: Constraint!
        view.snp.makeConstraints { make in
            make.leading.top.equalToSuperview()
            make.height.equalTo(10)
            width = make.width.equalToSuperview().multipliedBy(0.5).labeled("card width").constraint
        }
        
        view.snp.updateConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.2)
        }
        XCTAssertEqual(width.layoutConstraints[0].label, "card width")
        self.container.layoutSubtree()
        XCTAssertEqual(view.frame.width, 60)
        
        width.update(offset: 7)
        self.container.layoutSubtree()
        XCTAssertEqual(view.frame.width, 67)
        
        width.deactivate()
        XCTAssertEqual(self.container.snp_constraints.count, 2)
    }
    
    func testUpdateConstraintsAfterReferencedViewIsGone() {
        let view = View()
        let sibling = View()
        self.container.addSubview(view)
        self.container.addSubview(sibling)
        weak var goneView: View?
        autoreleasepool {
            let referencedView = View()
            goneView = referencedView
            self.container.addSubview(referencedView)
            view.snp.makeConstraints { make in
                make.top.equalTo(referencedView.snp.bottom)
                make.width.equalTo(referencedView)
            }
            referencedView.removeFromSuperview()
        }
        XCTAssertNil(goneView)
        
        view.snp.updateConstraints { make in
            make.top.equalTo(sibling.snp.bottom).offset(5)
            make.width.equalTo(50)
        }
        
        let installed = self.container.snp_constraints + view.snp_constraints
        XCTAssertEqual((installed as! [NSLayoutConstraint]).map(\.constant), [5, 50])
    }
    
    func testDescriptionAfterReferencedViewIsGone() {
        let view = View()
        self.container.addSubview(view)
        var top: Constraint!
        autoreleasepool {
            let referencedView = View()
            self.container.addSubview(referencedView)
            view.snp.makeConstraints { make in
                top = make.top.equalTo(referencedView.snp.bottom).offset(5).constraint
            }
            referencedView.removeFromSuperview()
        }
        
        XCTAssertTrue(top.layoutConstraints[0].description.contains(".top == (released).bottom + 5.0"))
    }
    
    func testUpdateConstraintsAddsMissingConstraints() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
        }
        
        view.snp.updateConstraints { make in
            make.leading.trailing.equalToSuperview().offset(20)
        }
        XCTAssertEqual((self.container.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [20, 20])
        
        view.snp.updateConstraints { make in
            make.leading.trailing.equalToSuperview().offset(30)
        }
        XCTAssertEqual((self.container.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [30, 30])
        
        view.snp.removeConstraints()
        XCTAssertEqual(self.container.snp_constraints.count, 0)
    }
    
    func testUpdateConstraintsKeepsCompetingRequests() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.height.equalTo(20)
        }
        
        view.snp.updateConstraints { make in
            make.width.equalTo(100).priority(.high)
            make.width.equalTo(40).priority(.low)
        }
        
        let widths = (view.snp_constraints as! [NSLayoutConstraint]).filter { $0.firstAttribute == .width }
        XCTAssertEqual(widths.map(\.constant).sorted(), [40, 100])
    }
    
    func testUpdateConstraintsUsesLastOfRepeatedRequests() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.equalTo(20)
        }
        
        view.snp.updateConstraints { make in
            make.width.equalTo(100)
            make.width.equalTo(40)
        }
        
        XCTAssertEqual((view.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [40])
    }
    
    func testUpdateConstraintsChangesMultiplierOfSamePriority() {
        for priorities in [[ConstraintPriority.high, .low], [.low, .high]] {
            let container = View()
            let view = View()
            container.addSubview(view)
            view.snp.makeConstraints { make in
                for priority in priorities {
                    make.width.equalToSuperview().multipliedBy(0.5).priority(priority)
                }
            }
            
            view.snp.updateConstraints { make in
                make.width.equalToSuperview().multipliedBy(0.25).priority(.high)
            }
            
            let installed = container.snp_constraints as! [NSLayoutConstraint]
            XCTAssertEqual(installed.first { $0.priority.rawValue == ConstraintPriority.high.value }?.multiplier, 0.25)
            XCTAssertEqual(installed.first { $0.priority.rawValue == ConstraintPriority.low.value }?.multiplier, 0.5)
        }
    }
    
    func testConstraintFromUpdateConstraintsControlsWholeGroup() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.leading.equalToSuperview()
        }
        var horizontal: Constraint!
        view.snp.updateConstraints { make in
            horizontal = make.leading.trailing.equalToSuperview().constraint
        }
        
        horizontal.update(offset: 20)
        XCTAssertEqual((self.container.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [20, 20])
        
        horizontal.deactivate()
        XCTAssertEqual(self.container.snp_constraints.count, 0)
    }
    
    func testConstraintFromUpdateConstraintsSurvivesLaterMultiplierChange() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.5)
        }
        var width: Constraint!
        view.snp.updateConstraints { make in
            width = make.width.equalToSuperview().multipliedBy(0.4).constraint
        }
        view.snp.updateConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.25)
        }
        
        width.update(offset: 10)
        
        let installed = self.container.snp_constraints as! [NSLayoutConstraint]
        XCTAssertEqual(installed.map(\.multiplier), [0.25])
        XCTAssertEqual(installed.map(\.constant), [10])
    }
    
    func testUpdateConstraintsAfterViewRejoinsSuperview() {
        for multiplier: CGFloat in [0.5, 0.25] {
            let container = View()
            let view = View()
            container.addSubview(view)
            view.snp.makeConstraints { make in
                make.width.equalToSuperview().multipliedBy(0.5)
            }
            view.removeFromSuperview()
            container.addSubview(view)
            
            view.snp.updateConstraints { make in
                make.width.equalToSuperview().multipliedBy(multiplier)
            }
            
            XCTAssertEqual((container.snp_constraints as! [NSLayoutConstraint]).map(\.multiplier), [multiplier])
        }
    }
    
    func testUpdateConstraintsWhileViewHasNoSuperview() {
        let view = View()
        let sibling = View()
        self.container.addSubview(view)
        self.container.addSubview(sibling)
        view.snp.makeConstraints { make in
            make.width.equalTo(sibling)
        }
        view.removeFromSuperview()
        
        view.snp.updateConstraints { make in
            make.width.equalTo(sibling).offset(5)
        }
        self.container.addSubview(view)
        view.snp.updateConstraints { make in
            make.width.equalTo(sibling).offset(5)
        }
        
        XCTAssertEqual((self.container.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [5])
    }
    
    func testFirstBaselineConstraint() {
        let view = View()
        let sibling = View()
        self.container.addSubview(view)
        self.container.addSubview(sibling)
        view.snp.makeConstraints { make in
            make.firstBaseline.equalTo(sibling)
        }
        
        let installed = self.container.snp_constraints as! [NSLayoutConstraint]
        XCTAssertEqual(installed.map(\.firstAttribute), [.firstBaseline])
        XCTAssertEqual(installed.map(\.secondAttribute), [.firstBaseline])
    }
    
    func testLayoutGuideLabelInDescription() {
        #if canImport(UIKit)
        let guide = UILayoutGuide()
        #else
        let guide = NSLayoutGuide()
        #endif
        self.container.addLayoutGuide(guide)
        guide.snp.setLabel("content column")
        var width: Constraint!
        guide.snp.makeConstraints { make in
            width = make.width.equalTo(10).constraint
        }
        
        XCTAssertTrue(width.layoutConstraints[0].description.contains("content column"))
    }
    
    func testUpdateConstraintsMatchesEveryRequestExactlyFirst() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.5).priority(.medium)
            make.width.equalToSuperview().multipliedBy(0.75).priority(.high)
            make.width.equalToSuperview().multipliedBy(0.25).priority(.low)
        }
        
        view.snp.updateConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.5).priority(.low)
            make.width.equalToSuperview().multipliedBy(0.5).priority(.medium)
        }
        
        let installed = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.priority.rawValue < $1.priority.rawValue }
        XCTAssertEqual(installed.map(\.multiplier), [0.5, 0.5, 0.75])
    }
    
    func testUpdateConstraintsLeavesDeactivatedConstraintsInactive() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.equalTo(100)
        }
        var width: Constraint!
        view.snp.updateConstraints { make in
            width = make.width.equalTo(120).constraint
        }
        width.deactivate()
        view.snp.makeConstraints { make in
            make.width.equalTo(200)
        }
        
        view.snp.updateConstraints { make in
            make.width.equalTo(220)
        }
        
        XCTAssertEqual((view.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [220])
    }
    
    func testUpdateConstraintsAddsConstraintWhileViewHasNoSuperview() {
        let view = View()
        let sibling = View()
        self.container.addSubview(view)
        self.container.addSubview(sibling)
        view.snp.makeConstraints { make in
            make.width.equalTo(sibling)
        }
        view.removeFromSuperview()
        
        view.snp.updateConstraints { make in
            make.size.equalTo(sibling)
        }
        XCTAssertEqual(self.container.snp_constraints.count, 0)
        
        self.container.addSubview(view)
        view.snp.updateConstraints { make in
            make.size.equalTo(sibling)
        }
        XCTAssertEqual(self.container.snp_constraints.count, 2)
    }
    
    func testUpdateConstraintsOfRemovedLayoutGuides() {
        let guides = [ConstraintLayoutGuide(), ConstraintLayoutGuide()]
        guides.forEach(self.container.addLayoutGuide)
        guides[0].snp.makeConstraints { make in
            make.width.equalTo(guides[1])
        }
        guides.forEach(self.container.removeLayoutGuide)
        
        guides[0].snp.updateConstraints { make in
            make.width.equalTo(guides[1]).offset(8)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 0)
    }
    
    func testUpdateConstraintsOfRemovedLayoutGuideWithFixedWidth() {
        let guide = ConstraintLayoutGuide()
        self.container.addLayoutGuide(guide)
        guide.snp.makeConstraints { make in
            make.width.equalTo(8)
        }
        self.container.removeLayoutGuide(guide)
        
        guide.snp.updateConstraints { make in
            make.width.equalTo(16)
        }
        XCTAssertEqual(self.container.snp_constraints.count, 0)
        
        self.container.addLayoutGuide(guide)
        guide.snp.updateConstraints { make in
            make.width.equalTo(16)
        }
        XCTAssertEqual((self.container.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [16])
    }
    
    func testUpdateConstraintsPrefersActiveConstraint() {
        let view = View()
        for offset in [8, 16] {
            view.removeFromSuperview()
            self.container.addSubview(view)
            view.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(offset)
            }
        }
        
        view.snp.updateConstraints { make in
            make.top.equalToSuperview().offset(24)
        }
        
        XCTAssertEqual((self.container.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [24])
    }
    
    func testUpdateConstraintsPrefersActiveConstraintWithOtherMultiplier() {
        let view = View()
        for multiplier: CGFloat in [1, 0.5] {
            view.removeFromSuperview()
            self.container.addSubview(view)
            view.snp.makeConstraints { make in
                make.width.equalToSuperview().multipliedBy(multiplier)
            }
        }
        
        view.snp.updateConstraints { make in
            make.width.equalToSuperview()
        }
        
        XCTAssertEqual((self.container.snp_constraints as! [NSLayoutConstraint]).map(\.multiplier), [1])
    }
    
    func testUpdateConstraintsLeavesNoCompetingConstraints() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.5).priority(.low)
            make.width.equalToSuperview().priority(.high)
        }
        
        view.snp.updateConstraints { make in
            make.width.equalToSuperview().multipliedBy(0.5).priority(.high)
        }
        
        let installed = self.container.snp_constraints as! [NSLayoutConstraint]
        XCTAssertEqual(installed.map(\.multiplier), [0.5, 0.5])
        XCTAssertEqual(Set(installed.map(\.priority.rawValue)), [ConstraintPriority.low.value, ConstraintPriority.high.value])
    }
    
    func testDeactivatedConstraintsDoNotPileUp() {
        let view = View()
        self.container.addSubview(view)
        for _ in 0..<3 {
            var width: Constraint!
            view.snp.updateConstraints { make in
                make.width.equalTo(100)
            }
            view.snp.updateConstraints { make in
                width = make.width.equalTo(120).constraint
            }
            width.deactivate()
        }
        
        XCTAssertEqual((view as LayoutConstraintItem).constraints.count, 0)
    }
    
    func testDescriptionOfDirectlyCreatedConstraint() {
        let view = View()
        view.snp.setLabel("child")
        self.container.snp.setLabel("parent")
        let width = LayoutConstraint(item: view, attribute: .width, relatedBy: .equal, toItem: self.container, attribute: .width, multiplier: 1, constant: 0)
        
        XCTAssertTrue(width.description.contains(":child.width == "))
        XCTAssertTrue(width.description.contains(":parent.width"))
    }
    
    func testUpdateConstraintsMovesConstraintToAnotherView() {
        let view = View()
        let sibling = View()
        self.container.addSubview(view)
        self.container.addSubview(sibling)
        var top: Constraint!
        view.snp.makeConstraints { make in
            top = make.top.equalToSuperview().offset(8).constraint
            make.height.equalToSuperview().multipliedBy(0.5)
        }
        
        view.snp.updateConstraints { make in
            make.top.equalTo(sibling.snp.bottom).offset(4)
            make.height.equalTo(50)
        }
        
        let installed = (self.container.snp_constraints + view.snp_constraints) as! [NSLayoutConstraint]
        XCTAssertEqual(installed.map(\.constant), [4, 50])
        XCTAssertTrue(installed[0].secondItem === sibling)
        
        top.update(offset: 12)
        XCTAssertEqual(installed[0].constant, 12)
    }
    
    func testUpdateConstraintsToRemovedViewKeepsActiveConstraint() {
        let view = View()
        let sibling = View()
        self.container.addSubview(view)
        self.container.addSubview(sibling)
        view.snp.makeConstraints { make in
            make.width.equalTo(120)
            make.width.equalTo(sibling)
        }
        sibling.removeFromSuperview()
        
        view.snp.updateConstraints { make in
            make.width.equalTo(sibling).offset(8)
        }
        
        XCTAssertEqual((view.snp_constraints as! [NSLayoutConstraint]).map(\.constant), [120])
        XCTAssertEqual(self.container.snp_constraints.count, 0)
    }
    
    func testUpdateConstraintsKeepsAspectRatio() {
        let view = View()
        self.container.addSubview(view)
        
        func installed() -> [String] {
            let constraints = (self.container.snp_constraints + view.snp_constraints) as! [NSLayoutConstraint]
            return constraints.map { constraint in
                let target = constraint.secondItem === view ? "ratio" : constraint.secondItem === self.container ? "superview" : "constant"
                return "\(target) \(constraint.multiplier) \(constraint.constant)"
            }.sorted()
        }
        
        view.snp.makeConstraints { make in
            make.width.equalTo(200)
        }
        view.snp.updateConstraints { make in
            make.width.equalTo(view.snp.height).multipliedBy(2)
        }
        XCTAssertEqual(installed(), ["constant 1.0 200.0", "ratio 2.0 0.0"])
        
        view.snp.remakeConstraints { make in
            make.width.equalTo(view.snp.height).multipliedBy(2)
            make.width.equalTo(200)
        }
        view.snp.updateConstraints { make in
            make.width.equalToSuperview()
        }
        XCTAssertEqual(installed(), ["ratio 2.0 0.0", "superview 1.0 0.0"])
        
        view.snp.remakeConstraints { make in
            make.width.equalTo(200)
            make.width.equalTo(view.snp.height).multipliedBy(2).priority(.high)
        }
        view.snp.updateConstraints { make in
            make.width.equalTo(view.snp.height).multipliedBy(2).priority(.required)
        }
        XCTAssertEqual(installed(), ["constant 1.0 200.0", "ratio 2.0 0.0"])
    }
    
    func testUpdateConstraintsKeepsLimitsAndFallbacks() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.width.lessThanOrEqualTo(300)
            make.width.equalToSuperview().priority(.high)
        }
        
        view.snp.updateConstraints { make in
            make.width.equalTo(200).priority(.low)
            make.width.greaterThanOrEqualTo(100)
        }
        
        let installed = (self.container.snp_constraints + view.snp_constraints) as! [NSLayoutConstraint]
        XCTAssertEqual(installed.map(\.constant).sorted(), [0, 100, 200, 300])
    }
    
    func testMultiplierFromFractionOfLiterals() {
        let view = View()
        self.container.addSubview(view)
        let count = 2
        view.snp.makeConstraints { make in
            make.width.equalToSuperview().multipliedBy(1 / 4)
            make.height.equalToSuperview().dividedBy(4 / 2.5)
            make.leading.equalToSuperview().dividedBy(4 / 3)
            make.trailing.equalToSuperview().multipliedBy(count)
        }
        
        let installed = self.container.snp_constraints as! [NSLayoutConstraint]
        XCTAssertEqual(installed.map { Double($0.multiplier) }, [0.25, 0.625, 0.75, 2])
    }
    
    func testSuperviewLayoutRegions() {
        let view = View()
        self.container.addSubview(view)
        
        func guide(for region: ConstraintLayoutRegion) -> AnyObject? {
            view.snp.remakeConstraints { make in
                make.top.equalToSuperview(region)
            }
            return (self.container.snp_constraints as! [NSLayoutConstraint])[0].secondItem
        }
        
        guard #available(iOS 26.0, tvOS 26.0, macOS 26.0, *) else {
            XCTAssertTrue(guide(for: .safeArea(avoidingCorners: .horizontal)) === self.container.safeAreaLayoutGuide)
            XCTAssertTrue(guide(for: .margins(avoidingCorners: .horizontal)) === self.container.layoutMarginsGuide)
            return
        }
        XCTAssertTrue(guide(for: .safeArea()) === self.container.layoutGuide(for: .safeArea()))
        XCTAssertTrue(guide(for: .safeArea(avoidingCorners: .horizontal)) === self.container.layoutGuide(for: .safeArea(cornerAdaptation: .horizontal)))
        XCTAssertTrue(guide(for: .safeArea(avoidingCorners: .vertical)) === self.container.layoutGuide(for: .safeArea(cornerAdaptation: .vertical)))
        XCTAssertTrue(guide(for: .margins(avoidingCorners: .horizontal)) === self.container.layoutGuide(for: .margins(cornerAdaptation: .horizontal)))
        #if canImport(UIKit)
        XCTAssertTrue(guide(for: .readableContent(avoidingCorners: .vertical)) === self.container.layoutGuide(for: .readableContent(cornerAdaptation: .vertical)))
        #endif
    }
    
    func testUpdateConstraintsMovesBetweenLayoutRegions() {
        let view = View()
        self.container.addSubview(view)
        view.snp.makeConstraints { make in
            make.top.equalToSuperview(.safeArea())
            make.bottom.lessThanOrEqualToSuperview(.safeArea())
        }
        
        view.snp.updateConstraints { make in
            make.top.equalToSuperview(.margins()).offset(8)
        }
        
        let installed = self.container.snp_constraints as! [NSLayoutConstraint]
        XCTAssertEqual(installed.filter { $0.relation == .equal }.map(\.constant), [8])
        XCTAssertEqual(installed.filter { $0.relation == .lessThanOrEqual }.map(\.constant), [0])
    }
    
    func testRemakeConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        v1.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(v2.snp.top).offset(50)
            make.left.equalTo(v2.snp.top).offset(50)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints installed")
        
        v1.snp.remakeConstraints { (make) -> Void in
            make.edges.equalTo(v2)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints installed")
        
    }
    
    func testRemoveConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        v1.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(v2).offset(50)
            make.left.equalTo(v2).offset(50)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints installed")
        
        print(self.container.snp_constraints)
        
        v1.snp.removeConstraints()
        
        print(self.container.snp_constraints)
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints installed")
        
    }
    
    func testPrepareConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        let constraints = v1.snp.prepareConstraints { (make) -> Void in
            make.edges.equalTo(v2)
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints installed")
        
        for constraint in constraints {
            constraint.activate()
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints installed")
        
        for constraint in constraints {
            constraint.deactivate()
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints installed")
        
    }
    
    func testReactivateConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        let constraints = v1.snp.prepareConstraints { (make) -> Void in
            make.edges.equalTo(v2)
            return
        }
        
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints installed")
        
        for constraint in constraints {
            constraint.activate()
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints installed")
        
        for constraint in constraints {
            constraint.deactivate()
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints installed")
    }
    
    func testActivateDeactivateConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        var c1: Constraint? = nil
        var c2: Constraint? = nil
        
        v1.snp.prepareConstraints { (make) -> Void in
            c1 = make.top.equalTo(v2.snp.top).offset(50).constraint
            c2 = make.left.equalTo(v2.snp.top).offset(50).constraint
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints")
        
        c1?.activate()
        c2?.activate()
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
        c1?.deactivate()
        c2?.deactivate()
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints")
        
        c1?.activate()
        c2?.activate()
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
    }
    
    func testSetIsActivatedConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        var c1: Constraint? = nil
        var c2: Constraint? = nil
        
        v1.snp.prepareConstraints { (make) -> Void in
            c1 = make.top.equalTo(v2.snp.top).offset(50).constraint
            c2 = make.left.equalTo(v2.snp.top).offset(50).constraint
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints")
        
        c1?.isActive = true
        c2?.isActive = false
        
        XCTAssertEqual(self.container.snp_constraints.count, 1, "Should have 1 constraint")
        
        c1?.isActive = true
        c2?.isActive = true
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
        c1?.isActive = false
        c2?.isActive = false
        
        XCTAssertEqual(self.container.snp_constraints.count, 0, "Should have 0 constraints")
        
    }
    
    func testEdgeConstraints() {
        let view = View()
        self.container.addSubview(view)
        
        view.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(self.container).offset(50.0)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        
        let constraints = self.container.snp_constraints as! [NSLayoutConstraint]
        
        XCTAssertEqual(constraints[0].constant, 50, "Should be 50")
        XCTAssertEqual(constraints[1].constant, 50, "Should be 50")
        XCTAssertEqual(constraints[2].constant, 50, "Should be 50")
        XCTAssertEqual(constraints[3].constant, 50, "Should be 50")
    }
    
    func testUpdateReferencedConstraints() {
        let v1 = View()
        let v2 = View()
        self.container.addSubview(v1)
        self.container.addSubview(v2)
        
        var c1: Constraint! = nil
        var c2: Constraint! = nil
        
        v1.snp.makeConstraints { (make) -> Void in
            c1 = make.top.equalTo(v2).offset(50).constraint
            c2 = make.bottom.equalTo(v2).offset(25).constraint
            return
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
        let constraints = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.constant > $1.constant }
        
        XCTAssertEqual(constraints[0].constant, 50, "Should be 50")
        XCTAssertEqual(constraints[1].constant, 25, "Should be 25")
        
        c1.update(offset: 15)
        c2.update(offset: 20)
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
        XCTAssertEqual(constraints[0].constant, 15, "Should be 15")
        XCTAssertEqual(constraints[1].constant, 20, "Should be 20")
        
        c1.update(inset: 15)
        c2.update(inset: 20)
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
        XCTAssertEqual(constraints[0].constant, 15, "Should be 15")
        XCTAssertEqual(constraints[1].constant, -20, "Should be -20")
        
    }
    
    func testInsetsAsConstraintsConstant() {
        let view = View()
        self.container.addSubview(view)
        
        view.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(self.container).inset(50.0)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        let constraints = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.constant > $1.constant }
        
        XCTAssertEqual(constraints[0].constant, 50, "Should be 50")
        XCTAssertEqual(constraints[1].constant, 50, "Should be 50")
        XCTAssertEqual(constraints[2].constant, -50, "Should be -50")
        XCTAssertEqual(constraints[3].constant, -50, "Should be -50")
    }
    
    func testConstraintInsetsAsImpliedEqualToConstraints() {
        let view = View()
        self.container.addSubview(view)
        
        view.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(ConstraintInsets(top: 25, left: 25, bottom: 25, right: 25))
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        
        let constraints = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.constant > $1.constant }
        
        XCTAssertEqual(constraints[0].constant, 25, "Should be 25")
        XCTAssertEqual(constraints[1].constant, 25, "Should be 25")
        XCTAssertEqual(constraints[2].constant, -25, "Should be -25")
        XCTAssertEqual(constraints[3].constant, -25, "Should be -25")
    }
    
    func testConstraintInsetsAsConstraintsConstant() {
        let view = View()
        self.container.addSubview(view)
        
        view.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(self.container).inset(ConstraintInsets(top: 25, left: 25, bottom: 25, right: 25))
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        
        let constraints = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.constant > $1.constant }
        
        XCTAssertEqual(constraints[0].constant, 25, "Should be 25")
        XCTAssertEqual(constraints[1].constant, 25, "Should be 25")
        XCTAssertEqual(constraints[2].constant, -25, "Should be -25")
        XCTAssertEqual(constraints[3].constant, -25, "Should be -25")
    }
    
    #if canImport(UIKit)
    @available(iOS 11.0, tvOS 11.0, *)
    func testConstraintDirectionalInsetsAsImpliedEqualToConstraints() {
        let view = View()
        self.container.addSubview(view)

        view.snp.makeConstraints { (make) -> Void in
            make.top.leading.bottom.trailing.equalTo(self.container).inset(ConstraintDirectionalInsets(top: 25, leading: 25, bottom: 25, trailing: 25))
        }

        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")


        let constraints = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.firstAttribute.rawValue < $1.firstAttribute.rawValue }

        let verify: (NSLayoutConstraint, NSLayoutConstraint.Attribute, CGFloat) -> Void = { constraint, attribute, constant in
          XCTAssertEqual(constraint.firstAttribute, attribute, "First attribute \(constraint.firstAttribute.rawValue) is not \(attribute.rawValue)")
          XCTAssertEqual(constraint.secondAttribute, attribute, "Second attribute \(constraint.secondAttribute.rawValue) is not \(attribute.rawValue)")
          XCTAssertEqual(constraint.constant, constant, "Attribute \(attribute.rawValue) should have constant \(constant)")
        }

        verify(constraints[0], .top, 25)
        verify(constraints[1], .bottom, -25)
        verify(constraints[2], .leading, 25)
        verify(constraints[3], .trailing, -25)
    }
    #endif

    #if canImport(UIKit)
    @available(iOS 11.0, tvOS 11.0, *)
    func testConstraintDirectionalInsetsAsConstraintsConstant() {
        let view = View()
        self.container.addSubview(view)

        view.snp.makeConstraints { (make) -> Void in
            make.top.leading.bottom.trailing.equalTo(self.container).inset(ConstraintDirectionalInsets(top: 25, leading: 25, bottom: 25, trailing: 25))
        }

        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")


        let constraints = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.firstAttribute.rawValue < $1.firstAttribute.rawValue }

        let verify: (NSLayoutConstraint, NSLayoutConstraint.Attribute, CGFloat) -> Void = { constraint, attribute, constant in
            XCTAssertEqual(constraint.firstAttribute, attribute, "First attribute \(constraint.firstAttribute.rawValue) is not \(attribute.rawValue)")
            XCTAssertEqual(constraint.secondAttribute, attribute, "Second attribute \(constraint.secondAttribute.rawValue) is not \(attribute.rawValue)")
            XCTAssertEqual(constraint.constant, constant, "Attribute \(attribute.rawValue) should have constant \(constant)")
        }

        verify(constraints[0], .top, 25)
        verify(constraints[1], .bottom, -25)
        verify(constraints[2], .leading, 25)
        verify(constraints[3], .trailing, -25)
    }
    #endif

    #if canImport(UIKit)
    @available(iOS 11.0, tvOS 11.0, *)
    func testConstraintDirectionalInsetsFallBackForNonDirectionalConstraints() {
        let view = View()
        self.container.addSubview(view)

        view.snp.makeConstraints { (make) -> Void in
            make.edges.equalTo(self.container).inset(ConstraintDirectionalInsets(top: 25, leading: 25, bottom: 25, trailing: 25))
        }

        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")


        let constraints = (self.container.snp_constraints as! [NSLayoutConstraint]).sorted { $0.firstAttribute.rawValue < $1.firstAttribute.rawValue }

        let verify: (NSLayoutConstraint, NSLayoutConstraint.Attribute, CGFloat) -> Void = { constraint, attribute, constant in
            XCTAssertEqual(constraint.firstAttribute, attribute, "First attribute \(constraint.firstAttribute.rawValue) is not \(attribute.rawValue)")
            XCTAssertEqual(constraint.secondAttribute, attribute, "Second attribute \(constraint.secondAttribute.rawValue) is not \(attribute.rawValue)")
            XCTAssertEqual(constraint.constant, constant, "Attribute \(attribute.rawValue) should have constant \(constant)")
        }

        verify(constraints[0], .left, 25)
        verify(constraints[1], .right, -25)
        verify(constraints[2], .top, 25)
        verify(constraints[3], .bottom, -25)
    }

    func testDirectionalInsetsOnEdgesFollowRightToLeftViews() {
        self.container.frame = CGRect(x: 0, y: 0, width: 300, height: 100)
        let view = View()
        self.container.semanticContentAttribute = .forceRightToLeft
        view.semanticContentAttribute = .forceRightToLeft
        self.container.addSubview(view)
        var edges: Constraint!
        
        view.snp.makeConstraints { make in
            edges = make.edges.equalToSuperview().inset(ConstraintDirectionalInsets(top: 0, leading: 40, bottom: 0, trailing: 0)).constraint
        }
        self.container.layoutSubtree()
        XCTAssertEqual(view.frame, CGRect(x: 0, y: 0, width: 260, height: 100))
        
        edges.update(inset: ConstraintDirectionalInsets(top: 0, leading: 0, bottom: 0, trailing: 30))
        self.container.layoutSubtree()
        XCTAssertEqual(view.frame, CGRect(x: 30, y: 0, width: 270, height: 100))
    }

    func testDirectionalInsetOnCenterFollowsRightToLeftViews() {
        self.container.frame = CGRect(x: 0, y: 0, width: 300, height: 100)
        let view = View()
        view.semanticContentAttribute = .forceRightToLeft
        self.container.addSubview(view)
        
        view.snp.makeConstraints { make in
            make.size.equalTo(10)
            make.center.equalToSuperview().inset(ConstraintDirectionalInsets(top: 0, leading: 40, bottom: 0, trailing: 0))
        }
        self.container.layoutSubtree()
        
        XCTAssertEqual(view.center.x, 130)
    }
    #endif

    func testSizeConstraints() {
        let view = View()
        self.container.addSubview(view)
        
        view.snp.makeConstraints { (make) -> Void in
            make.size.equalTo(CGSize(width: 50, height: 50))
            make.left.top.equalTo(self.container)
        }
        
        XCTAssertEqual(view.snp_constraints.count, 2, "Should have 2 constraints")
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
        let constraints = view.snp_constraints as! [NSLayoutConstraint]

        // no guarantee which order the constraints are in, but we should test their couple
        let widthHeight = (LayoutAttribute.width.rawValue, LayoutAttribute.height.rawValue)
        let heightWidth = (widthHeight.1, widthHeight.0)
        let firstSecond = (constraints[0].firstAttribute.rawValue, constraints[1].firstAttribute.rawValue)

        // constraint values are correct in either width, height or height, width order
        XCTAssertTrue(firstSecond == widthHeight || firstSecond == heightWidth, "2 contraint values should match")
        XCTAssertEqual(constraints[0].constant, 50, "Should be 50")
        XCTAssertEqual(constraints[1].constant, 50, "Should be 50")
    }
    
    func testCenterConstraints() {
        let view = View()
        self.container.addSubview(view)
        
        view.snp.makeConstraints { (make) -> Void in
            make.center.equalTo(self.container).offset(50.0)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 2, "Should have 2 constraints")
        
        
        if let constraints = self.container.snp_constraints as? [NSLayoutConstraint], constraints.count > 0 {
        
            XCTAssertEqual(constraints[0].constant, 50, "Should be 50")
            XCTAssertEqual(constraints[1].constant, 50, "Should be 50")
        }
    }
    
    func testConstraintIdentifier() {
        let identifier = "Test-Identifier"
        let view = View()
        self.container.addSubview(view)
        
        view.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(self.container.snp.top).labeled(identifier)
        }
        
        let constraints = container.snp_constraints as! [NSLayoutConstraint]
        XCTAssertEqual(constraints[0].identifier, identifier, "Identifier should be 'Test'")
    }
    
    func testEdgesToEdges() {
        var fromAttributes = Set<LayoutAttribute>()
        var toAttributes = Set<LayoutAttribute>()
        
        let view = View()
        self.container.addSubview(view)
        
        view.snp.remakeConstraints { (make) -> Void in
            make.edges.equalTo(self.container.snp.edges)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        for constraint in (container.snp_constraints as! [NSLayoutConstraint]) {
            fromAttributes.insert(constraint.firstAttribute)
            toAttributes.insert(constraint.secondAttribute)
        }
        
        XCTAssert(fromAttributes == [.top, .left, .bottom, .right])
        XCTAssert(toAttributes == [.top, .left, .bottom, .right])
    }

    func testDirectionalEdgesToDirectionalEdges() {
        var fromAttributes = Set<LayoutAttribute>()
        var toAttributes = Set<LayoutAttribute>()
        
        let view = View()
        self.container.addSubview(view)
        
        view.snp.remakeConstraints { (make) -> Void in
            make.directionalEdges.equalTo(self.container.snp.directionalEdges)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        for constraint in (container.snp_constraints as! [NSLayoutConstraint]) {
            fromAttributes.insert(constraint.firstAttribute)
            toAttributes.insert(constraint.secondAttribute)
        }
        
        XCTAssert(fromAttributes == [.top, .leading, .bottom, .trailing])
        XCTAssert(toAttributes == [.top, .leading, .bottom, .trailing])
    }
    
    #if canImport(UIKit)
    func testEdgesToMargins() {
        var fromAttributes = Set<LayoutAttribute>()
        var toAttributes = Set<LayoutAttribute>()
        
        let view = View()
        self.container.addSubview(view)
        
        view.snp.remakeConstraints { (make) -> Void in
            make.edges.equalTo(self.container.snp.margins)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        for constraint in (container.snp_constraints as! [NSLayoutConstraint]) {
            fromAttributes.insert(constraint.firstAttribute)
            toAttributes.insert(constraint.secondAttribute)
        }
        
        XCTAssert(fromAttributes == [.top, .left, .bottom, .right])
        XCTAssert(toAttributes == [.topMargin, .leftMargin, .bottomMargin, .rightMargin])
        
        fromAttributes.removeAll()
        toAttributes.removeAll()
        
        view.snp.remakeConstraints { (make) -> Void in
            make.margins.equalTo(self.container.snp.edges)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        for constraint in (container.snp_constraints as! [NSLayoutConstraint]) {
            fromAttributes.insert(constraint.firstAttribute)
            toAttributes.insert(constraint.secondAttribute)
        }
        
        XCTAssert(toAttributes == [.top, .left, .bottom, .right])
        XCTAssert(fromAttributes == [.topMargin, .leftMargin, .bottomMargin, .rightMargin])
        
    }

    func testDirectionalEdgesToDirectionalMargins() {
        var fromAttributes = Set<LayoutAttribute>()
        var toAttributes = Set<LayoutAttribute>()
        
        let view = View()
        self.container.addSubview(view)
        
        view.snp.remakeConstraints { (make) -> Void in
            make.directionalEdges.equalTo(self.container.snp.directionalMargins)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        for constraint in (container.snp_constraints as! [NSLayoutConstraint]) {
            fromAttributes.insert(constraint.firstAttribute)
            toAttributes.insert(constraint.secondAttribute)
        }
        
        XCTAssert(fromAttributes == [.top, .leading, .bottom, .trailing])
        XCTAssert(toAttributes == [.topMargin, .leadingMargin, .bottomMargin, .trailingMargin])
        
        fromAttributes.removeAll()
        toAttributes.removeAll()
        
        view.snp.remakeConstraints { (make) -> Void in
            make.directionalMargins.equalTo(self.container.snp.directionalEdges)
        }
        
        XCTAssertEqual(self.container.snp_constraints.count, 4, "Should have 4 constraints")
        
        for constraint in (container.snp_constraints as! [NSLayoutConstraint]) {
            fromAttributes.insert(constraint.firstAttribute)
            toAttributes.insert(constraint.secondAttribute)
        }
        
        XCTAssert(toAttributes == [.top, .leading, .bottom, .trailing])
        XCTAssert(fromAttributes == [.topMargin, .leadingMargin, .bottomMargin, .trailingMargin])
        
    }
    
    func testLayoutGuideConstraints() {
        let vc = UIViewController()
        vc.view = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        
        vc.view.addSubview(self.container)
        
        self.container.snp.makeConstraints { (make) -> Void in
            make.top.equalTo(vc.topLayoutGuide.snp.bottom)
            make.bottom.equalTo(vc.bottomLayoutGuide.snp.top)
        }
         
        XCTAssertEqual(vc.view.snp_constraints.count, 2, "Should have 2 constraints installed")
    }
    #endif
    
    func testCanSetLabel() {
        self.container.snp.setLabel("Hello World")

        XCTAssertEqual(self.container.snp.label(), "Hello World")
    }
    
    func testPriorityShortcuts() {
        let view = View()
        self.container.addSubview(view)
        
        view.snp.remakeConstraints { make in
            make.left.equalTo(1000.0).priority(.required)
        }
        XCTAssertEqual(self.container.snp_constraints.count, 1, "Should have 1 constraint")
        XCTAssertEqual(self.container.snp_constraints.first?.priority, ConstraintPriority.required.value)
        
        view.snp.remakeConstraints { make in
            make.left.equalTo(1000.0).priority(.low)
        }
        XCTAssertEqual(self.container.snp_constraints.count, 1, "Should have 1 constraint")
        XCTAssertEqual(self.container.snp_constraints.first?.priority, ConstraintPriority.low.value)
        
        view.snp.remakeConstraints { make in
            make.left.equalTo(1000.0).priority(ConstraintPriority.low.value + 1)
        }
        XCTAssertEqual(self.container.snp_constraints.count, 1, "Should have 1 constraint")
        XCTAssertEqual(self.container.snp_constraints.first?.priority, ConstraintPriority.low.value + 1)
    }

    func testUpdatePriorityFromAndToRequired() {
        let view = View()
        self.container.addSubview(view)
        var width: Constraint!
        view.snp.makeConstraints { make in
            width = make.width.equalTo(100).constraint
            make.width.equalTo(40).priority(.high)
            make.leading.top.equalToSuperview()
            make.height.equalTo(10)
        }
        self.container.layoutSubtree()
        XCTAssertEqual(view.frame.width, 100)
        
        width.update(priority: .low)
        self.container.layoutSubtree()
        XCTAssertEqual(view.frame.width, 40)
        
        width.update(priority: .required)
        self.container.layoutSubtree()
        XCTAssertEqual(view.frame.width, 100)
    }
    
    @available(*, deprecated)
    func testDeprecatedPriorityUpdates() {
        let view = View()
        self.container.addSubview(view)
        var width: Constraint!
        view.snp.makeConstraints { make in
            width = make.width.equalTo(100).constraint
        }
        let updates: [(() -> Void, ConstraintPriority)] = [
            (width.updatePriorityHigh, .high),
            (width.updatePriorityMedium, .medium),
            (width.updatePriorityLow, .low),
            (width.updatePriorityRequired, .required),
        ]
        for (update, priority) in updates {
            update()
            XCTAssertEqual(width.layoutConstraints.map(\.priority.rawValue), [priority.value])
        }
    }
    
    func testUpdateOffsetKeepsPriorityFromUpdateConstraints() {
        let view = View()
        self.container.addSubview(view)
        var width: Constraint!
        view.snp.makeConstraints { make in
            width = make.width.equalTo(100).priority(.high).constraint
        }
        view.snp.updateConstraints { make in
            make.width.equalTo(100).priority(.low)
        }
        
        width.update(offset: 120)
        
        XCTAssertEqual(width.layoutConstraints.map(\.constant), [120])
        XCTAssertEqual(width.layoutConstraints.map(\.priority.rawValue), [ConstraintPriority.low.value])
    }

    func testPriorityStride() {
        let highPriority: ConstraintPriority = .high
        let higherPriority: ConstraintPriority = ConstraintPriority.high.advanced(by: 1)
        XCTAssertEqual(higherPriority.value, highPriority.value + 1)
    }
}
