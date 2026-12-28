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

/// An area of a view that keeps content clear of system elements.
///
/// Before iOS 26, tvOS 26, visionOS 26 and macOS 26, the system cannot avoid corners. There, a region is the plain layout guide.
public struct ConstraintLayoutRegion {

    #if canImport(UIKit)
    public typealias Axis = NSLayoutConstraint.Axis
    #else
    public typealias Axis = NSUserInterfaceLayoutOrientation
    #endif

    internal let layoutGuide: (ConstraintView) -> ConstraintLayoutGuide

    /// The safe area.
    ///
    /// - Parameter axis: The direction in which the area shrinks to avoid rounded corners and window controls.
    public static func safeArea(avoidingCorners axis: Axis? = nil) -> ConstraintLayoutRegion {
        return ConstraintLayoutRegion { view in
            if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, macOS 26.0, *) {
                return view.layoutGuide(for: .safeArea(cornerAdaptation: .init(axis)))
            }
            return view.safeAreaLayoutGuide
        }
    }

    /// The layout margins.
    ///
    /// - Parameter axis: The direction in which the area shrinks to avoid rounded corners and window controls.
    public static func margins(avoidingCorners axis: Axis? = nil) -> ConstraintLayoutRegion {
        return ConstraintLayoutRegion { view in
            if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, macOS 26.0, *) {
                return view.layoutGuide(for: .margins(cornerAdaptation: .init(axis)))
            }
            return view.layoutMarginsGuide
        }
    }

    #if canImport(UIKit)
    /// The area with a comfortable width for reading.
    ///
    /// - Parameter axis: The direction in which the area shrinks to avoid rounded corners and window controls.
    public static func readableContent(avoidingCorners axis: Axis? = nil) -> ConstraintLayoutRegion {
        return ConstraintLayoutRegion { view in
            if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, *) {
                return view.layoutGuide(for: .readableContent(cornerAdaptation: .init(axis)))
            }
            return view.readableContentGuide
        }
    }
    #endif

}

@available(iOS 26.0, tvOS 26.0, visionOS 26.0, macOS 26.0, *)
extension Optional where Wrapped == ConstraintView.LayoutRegion.AdaptivityAxis {

    fileprivate init(_ axis: ConstraintLayoutRegion.Axis?) {
        switch axis {
        case .horizontal:
            self = .horizontal
        case .vertical:
            self = .vertical
        default:
            self = nil
        }
    }

}
