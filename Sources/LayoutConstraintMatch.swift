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

/// A request of an update, and the installed constraint that it changes.
internal struct LayoutConstraintMatch {
    
    internal let request: LayoutConstraint
    internal var existing: LayoutConstraint?
    
    /// Gives each request its own existing constraint. Repeated requests share one match, so the last one wins.
    ///
    /// All requests get their closest matches before any request gets a looser one.
    /// Otherwise a request could take the constraint that a later request describes exactly.
    internal static func matches(for requests: [LayoutConstraint], in existing: [LayoutConstraint]) -> [LayoutConstraintMatch] {
        var matches: [LayoutConstraintMatch] = []
        for request in requests where !matches.contains(where: { $0.request == request }) {
            matches.append(LayoutConstraintMatch(request: request, existing: nil))
        }
        
        // A changed priority comes last. Otherwise the changed constraint can compete with one that already has that priority.
        let rules: [(LayoutConstraint, LayoutConstraint) -> Bool] = [
            { $0 == $1 },
            { $0.hasSameRelationship(as: $1) && $0.priority == $1.priority },
            // While the other view is outside the view tree, the request cannot be installed. The active constraint has to stay.
            { $1.connectsOneViewTree && $0.competes(with: $1) },
            { $0.hasSameRelationship(as: $1) && $0.multiplier == $1.multiplier },
            { $0.hasSameRelationship(as: $1) },
        ]
        // A view that left its superview and came back can have inactive constraints next to their active replacements.
        for candidates in [existing.filter(\.isActive), existing.filter { !$0.isActive }] {
            var unclaimed = candidates
            for isMatch in rules {
                for index in matches.indices where matches[index].existing == nil {
                    let request = matches[index].request
                    guard let match = unclaimed.first(where: { isMatch($0, request) }) else {
                        continue
                    }
                    matches[index].existing = match
                    unclaimed.removeAll { $0 === match }
                }
            }
        }
        return matches
    }
    
}
