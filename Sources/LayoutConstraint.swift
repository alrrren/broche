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
    
    #if !canImport(UIKit)
    // AppKit declares this initializer outside the main actor, so the override has to match it.
    nonisolated public override init() {
        super.init()
    }
    #endif
    
}

#if !canImport(UIKit)
// The main actor protects this class, but AppKit's superclass keeps the compiler from inferring that it is Sendable.
extension LayoutConstraint: @unchecked Sendable {
}
#endif

internal func ==(lhs: LayoutConstraint, rhs: LayoutConstraint) -> Bool {
    // If firstItem or secondItem on either constraint has a dangling pointer
    // this comparison can cause a crash. The solution for this is to ensure
    // your layout code hold strong references to things like Views, LayoutGuides
    // and LayoutAnchors as SnapKit will not keep strong references to any of these.
    return lhs.priority == rhs.priority && lhs.hasSameRelationship(as: rhs)
}

extension LayoutConstraint {
    
    /// Compares everything except the constant and the priority, the two values that can change on an installed constraint.
    internal func hasSameRelationship(as other: LayoutConstraint) -> Bool {
        return self.firstAttribute == other.firstAttribute &&
               self.secondAttribute == other.secondAttribute &&
               self.relation == other.relation &&
               self.multiplier == other.multiplier &&
               self.secondItem === other.secondItem &&
               self.firstItem === other.firstItem
    }
    
}
