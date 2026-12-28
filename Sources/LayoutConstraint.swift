//
//  SnapKit
//
//  Copyright (c) 2011-Present SnapKit Team - https://github.com/SnapKit
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.

#if canImport(UIKit)
    import UIKit
#else
    import AppKit
#endif


public class LayoutConstraint : NSLayoutConstraint {

    // Swift runtimes before iOS 26.4 can crash in a deinitializer that is isolated to the main actor.
    // https://github.com/swiftlang/swift/issues/88036
    nonisolated deinit {}
    
    public var label: String? {
        get {
            return self.identifier
        }
        set {
            self.identifier = newValue
        }
    }
    
    internal weak var constraint: Constraint? = nil
    
    /// Constraints from `updateConstraints` that control this one together with `constraint`.
    internal private(set) var laterHandles: NSHashTable<Constraint>?
    
    // NSLayoutConstraint does not keep its items alive, so reading `firstItem` or `secondItem` can crash after a view is gone.
    internal private(set) weak var fromItem: AnyObject? = nil
    internal private(set) weak var toItem: AnyObject? = nil
    internal private(set) var tracksItems = false
    
    /// The app deactivated this constraint. The system can also make a constraint inactive, when a view leaves its superview.
    internal var isDeactivated = false
    
    #if !canImport(UIKit)
    // AppKit declares this initializer outside the main actor, so the override has to match it.
    nonisolated public override init() {
        super.init()
    }
    #endif
    
}

internal func ==(lhs: LayoutConstraint, rhs: LayoutConstraint) -> Bool {
    return lhs.priority == rhs.priority && lhs.multiplier == rhs.multiplier && lhs.hasSameRelationship(as: rhs)
}

extension LayoutConstraint {
    
    /// Compares what the constraint connects, not its multiplier, constant or priority.
    internal func hasSameRelationship(as other: LayoutConstraint) -> Bool {
        return self.firstAttribute == other.firstAttribute &&
               self.secondAttribute == other.secondAttribute &&
               self.relation == other.relation &&
               self.toItem === other.toItem &&
               self.fromItem === other.fromItem
    }
    
    /// Whether the constraint sets the same attribute to one exact value at the same priority.
    /// Two such constraints compete, so an update that points the attribute at another view means to move it.
    /// A ratio between two sides of the same view does not compete, because it works together with a fixed width or height.
    internal func competes(with other: LayoutConstraint) -> Bool {
        return self.toItem !== self.fromItem && other.toItem !== other.fromItem &&
               self.fromItem === other.fromItem &&
               self.firstAttribute == other.firstAttribute &&
               self.relation == .equal && other.relation == .equal &&
               self.priority == other.priority
    }
    
    /// Takes over the values of `request` and returns the layout constraint to install.
    internal func updated(to request: LayoutConstraint) -> LayoutConstraint {
        let installed: LayoutConstraint
        if self.hasSameRelationship(as: request) && self.multiplier == request.multiplier {
            self.constant = request.constant
            self.priority = request.priority
            installed = self
        } else {
            // Auto Layout cannot change the multiplier or the items of an existing constraint, so the new one takes its place.
            self.isActive = false
            let handles = (self.laterHandles?.allObjects ?? []) + [self.constraint].compactMap { $0 }
            handles.forEach { $0.replace(self, with: request) }
            request.constraint = self.constraint
            request.label = request.label ?? self.label
            request.laterHandles = self.laterHandles
            installed = request
        }
        return installed
    }
    
    internal func addHandle(_ handle: Constraint) {
        let handles = self.laterHandles ?? .weakObjects()
        handles.add(handle)
        self.laterHandles = handles
    }
    
    internal func track(from fromItem: AnyObject, to toItem: AnyObject?) {
        self.fromItem = fromItem
        self.toItem = toItem
        self.tracksItems = true
    }
    
    /// Activates the constraint, except between two separate view trees, where the system would stop the app.
    internal func activateInViewTree() {
        if !self.isActive && self.connectsOneViewTree {
            self.isActive = true
        }
    }
    
    internal var connectsOneViewTree: Bool {
        guard let root = rootView(of: self.fromItem) else {
            return false
        }
        guard let toItem = self.toItem else {
            return true
        }
        return root === rootView(of: toItem)
    }
    
}

private func rootView(of item: AnyObject?) -> ConstraintView? {
    var view = item as? ConstraintView ?? (item as? ConstraintLayoutGuide)?.owningView
    while let superview = view?.superview {
        view = superview
    }
    return view
}
