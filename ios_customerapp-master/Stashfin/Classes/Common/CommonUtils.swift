//
//  CommonUtils.swift
//  Stashfin
//
//  Created by Mac on 06/01/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation

class CommonUtils: NSObject {
    
    private static var instance: CommonUtils?
    static func shared() -> CommonUtils{
        if instance == nil {
            instance = CommonUtils()
        }
        return instance!
    }
    
    func JSONtoData(jsonObject: [String: Any], completion: (_ data: Data) -> Void) {
        do {
            let data = try JSONSerialization.data(withJSONObject: jsonObject, options: [])
            completion(data)
        }
        catch { debugPrint(error) }
    }
    
    func dataToJSON(data: Data, completion: (_ json: AnyObject) -> Void) {
        do {
            let nsJSON = try JSONSerialization.jsonObject(with: data, options: [])
            completion(nsJSON as AnyObject)
        }
        catch { debugPrint(error) }
    }
    
    func dataToString(data: Data?) -> String {
        if let data = data {
            return String(data: data, encoding: String.Encoding.utf8) ?? ""
        }
        return ""
    }
    
    func JSONToString(jsonObject: Any) -> String {
        do {
            let data =  try JSONSerialization.data(withJSONObject: jsonObject, options: .fragmentsAllowed)
            return String(data: data, encoding: String.Encoding.utf8) ?? ""
        }
        catch { return "" }
    }
    
    func JSONtoModel<T>(jsonObject: Any, type: T.Type, completion: (_ list: T) -> Void) where T : Decodable {
        do {
            if (JSONSerialization.isValidJSONObject(jsonObject)) {
                if let jsonData = try? JSONSerialization.data(withJSONObject: jsonObject, options: []) {
                    let list = try JSONDecoder().decode(type.self, from: jsonData)
                    completion(list)
                }
            }
        }
        catch { debugPrint(error) }
    }
    
    func modelToData<T: Encodable>(_ object: T, completion: (_ data: Data) -> Void) {
        do {
            let data = try JSONEncoder().encode(object)
            completion(data)
        }
        catch { debugPrint(error) }
    }
    
    func modelToJson<T: Encodable>(_ object: T, completion: (_ json: [String: Any]?) -> Void) {
        do {
            let modelData = try JSONEncoder().encode(object)
            let nsJSON = try JSONSerialization.jsonObject(with: modelData, options: [])  as? [String: Any]
            completion(nsJSON)
        }
        catch { debugPrint(error) }
    }
    
    func dataToModel<T: Decodable>(data: Data, type: T.Type, completion: (_ type: T) -> Void) {
        do {
            let model = try JSONDecoder().decode(type, from: data)
            completion(model)
        }
        catch { debugPrint(error) }
    }
    
    func checkForReachabilityMode() -> Bool {
        if !ReachabilityManager.isReachable() {
            CommonAlert.shared().showOfflineAlert()
            return false
        }
        return true
    }
    
    func saveData(value: Any?, key: String) {
        if let value = value {
            UserDefaults.standard.setSecretObject(value, forKey: key)
        }
        else {
            UserDefaults.standard.setSecretObject(nil, forKey: key)
        }
    }
    
    func getDataFromSecretUserDefault(key: String) -> Any? {
        return UserDefaults.standard.secretObject(forKey: key)
    }
    
    func getOSVersion() -> String {
        return "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
    }
    
    func getSourceOS() -> String {
        return "ios"
    }
    
    func getDeviceID() -> String {
        // Fetch 16 digit uuid
        if let uuid =  CommonUtils.shared().getDataFromSecretUserDefault(key: "deviceId"){
            return "\(uuid)"
        }
        else {
            var uuid = NSNumber(value: 1 + arc4random_uniform(9)).stringValue
            var i = 0

            while i < 16 {
                uuid.append(NSNumber(value: arc4random_uniform(10)).stringValue)
                i += 1
            }
            CommonUtils.shared().saveData(value: uuid, key: "deviceId")
            return uuid
        }
    }
    
    enum Network: String {
        case wifi = "en0"
        case cellular = "pdp_ip0"
        //... case ipv4 = "ipv4"
        //... case ipv6 = "ipv6"
    }
    
    func getIPAddress(for network: Network) -> String {
        var ipAddress = "192.168.1.1" //default IP
        
        // Get list of all interfaces on the local machine:
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else { return ipAddress }
        guard let firstAddr = ifaddr else { return ipAddress }
        
        // For each interface ...
        for ifptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ifptr.pointee
            
            // Check for IPv4 or IPv6 interface:
            let addrFamily = interface.ifa_addr.pointee.sa_family
            if addrFamily == UInt8(AF_INET) || addrFamily == UInt8(AF_INET6) {
                
                // Check interface name:
                let name = String(cString: interface.ifa_name)
                if name == network.rawValue {
                    
                    // Convert interface address to a human readable string:
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface.ifa_addr, socklen_t(interface.ifa_addr.pointee.sa_len),
                                &hostname, socklen_t(hostname.count),
                                nil, socklen_t(0), NI_NUMERICHOST)
                    ipAddress = String(cString: hostname)
                }
            }
        }
        freeifaddrs(ifaddr)
        
        return ipAddress
    }
    
    func getOTPResendTime() -> NSInteger {
        return ServiceUrl.TESTING_MODE ? 20 : 60
    }
    
    func getValidatedString(string: Any?) -> String {
        if let str = string as? String {
            return str
        }
        else if let str = string as? Double {
            return "\(str)"
        }
        else if let str = string as? Int {
            return "\(str)"
        }
        
        return ""
    }
    
    func timeFormatted(_ totalSeconds: Int) -> String {
        let seconds: Int = totalSeconds % 60
        let minutes: Int = (totalSeconds / 60) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func getTopPadding() -> CGFloat {
        if #available(iOS 11.0, *) {
            if let window = UIApplication.shared.keyWindow {
                return window.safeAreaInsets.top
            }
        }
        return 20 //status bar height
    }
    
    func getBottomPadding() -> CGFloat {
        if #available(iOS 11.0, *) {
            if let window = UIApplication.shared.keyWindow {
                return window.safeAreaInsets.bottom
            }
        }
        return 0
    }
    
    func removeVCsFromNavigationStack(fromTargetClass: AnyClass) {
        // Delay execution of block
        // Remove VCs from navigation stack after delay so that when user click back button, user lands on screen just before fromTargetClass
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            DispatchQueue.main.async {
                var vcs = CommonHandler.shared().currentNavController.viewControllers
                
                if let index = vcs.firstIndex (where: { $0.isKind(of: fromTargetClass.self) }) {
                    vcs.removeSubrange(index..<vcs.count-1)
                }

                CommonHandler.shared().currentNavController.viewControllers = vcs
            }
        }
    }
    
    func getSpecificVC(targetClass: AnyClass, navController: UINavigationController?) -> UIViewController? {
        if let navController = navController {
            for controller in navController.viewControllers.reversed() {
                if controller.isKind(of: targetClass.self) {
                    return controller
                }
            }
        }
        
        return nil
    }
    
    func intializeViewController(vcIdentifier: String, storyboardName: String) -> UIViewController {
        let storyboard = UIStoryboard.init(name: storyboardName, bundle: nil)
        return storyboard.instantiateViewController(withIdentifier: vcIdentifier)
    }
    
    func getFormattedDay(day: Int) -> String {
        var appendString = ""
        
        switch day {
        case 1, 21, 31 : appendString = "st"
        case 2, 22 : appendString = "nd"
        case 3, 23 : appendString = "rd"
        default: appendString = "th"
        }
        
        return day == 0 ? "" : "\(day)\(appendString)"
    }
}
