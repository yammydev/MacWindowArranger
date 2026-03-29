//
//  WindowManager.swift
//  rearrange
//
//  Created by Yuta Yamamoto on 2023/02/09.
//

import Foundation
import CoreGraphics
import AppKit

class WindowManager {
    
    static func windows() -> [NSDictionary]? {
        guard let list = CGWindowListCopyWindowInfo([.excludeDesktopElements, .optionOnScreenOnly], kCGNullWindowID) else { return nil }
        return list as? [NSDictionary]
    }
    
    static func find(name: String) -> Int? {
        guard let windows = Self.windows() else { return nil }
        var pid: Int? = nil
        for window in windows {
            let appName = window[kCGWindowOwnerName] as! String
            if appName.contains(name) {
                pid = window[kCGWindowOwnerPID] as? Int
                break
            }
        }
        return pid
    }
    
    static func move(pid: Int, x: Int, y: Int, width: Int, height: Int) -> Void {
        let appRef = AXUIElementCreateApplication(pid_t(pid))
        var value: AnyObject?
        _ = AXUIElementCopyAttributeValue(appRef, kAXWindowsAttribute as CFString, &value)
        guard let windowList = value as? [AXUIElement] else { return }
        for window in windowList {
            print("Moving a window of PID \(pid) to (\(x), \(y))")
            var newPoint = CGPoint(x: x, y: y)
            let position: CFTypeRef = AXValueCreate(AXValueType(rawValue: kAXValueCGPointType)!, &newPoint)!
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, position)
            var newSize = CGSize(width: width, height: height)
            let size: CFTypeRef = AXValueCreate(AXValueType(rawValue: kAXValueCGSizeType)!, &newSize)!
            AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, size)
        }
    }
    
    static func move(name: String, x: Int, y: Int, width: Int, height: Int) -> Void {
        guard let pid = find(name: name) else { return }
        move(pid: pid, x: x, y: y, width: width, height: height)
    }

}
