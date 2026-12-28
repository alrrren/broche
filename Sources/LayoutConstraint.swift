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
    internal lazy var laterHandles = NSHashTable<Constraint>.weakObjects()
    
    // NSLayoutConstraint does not keep its items alive, so reading `firstItem` or `secondItem` can crash after a view is gone.
    internal weak var fromItem: AnyObject? = nil
    internal weak var toItem: AnyObject? = nil
    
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
    
    /// Takes over the values of `request` and returns the layout constraint that is installed afterwards.
    internal func updated(to request: LayoutConstraint) -> LayoutConstraint {
        let installed: LayoutConstraint
        if self.multiplier == request.multiplier {
            self.constant = request.constant
            self.priority = request.priority
            installed = self
        } else {
            // Auto Layout cannot change the multiplier of an existing constraint, so the new one takes its place.
            self.isActive = false
            let handles = self.laterHandles.allObjects + [self.constraint].compactMap { $0 }
            handles.forEach { $0.replace(self, with: request) }
            request.constraint = self.constraint
            request.label = request.label ?? self.label
            request.laterHandles = self.laterHandles
            installed = request
        }
        
        // The system removes constraints when a view leaves its superview.
        // It stops the app when a constraint becomes active between two separate view trees.
        if !installed.isActive && installed.connectsOneViewTree {
            installed.isActive = true
        }
        return installed
    }
    
    private var connectsOneViewTree: Bool {
        guard let toItem = self.toItem else {
            return true
        }
        return rootView(of: self.fromItem) === rootView(of: toItem)
    }
    
}

private func rootView(of item: AnyObject?) -> ConstraintView? {
    var view = item as? ConstraintView ?? (item as? ConstraintLayoutGuide)?.owningView
    while let superview = view?.superview {
        view = superview
    }
    return view
}
