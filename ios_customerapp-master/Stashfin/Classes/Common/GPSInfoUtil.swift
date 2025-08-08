//
//  GPSInfoUtil.swift
//  Stashfin
//
//  Created by iMac on 27/07/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import CoreLocation
import CoreTelephony


class GPSInfoUtil: NSObject {
    
    private static var instance: GPSInfoUtil?
    
    // MARK: - CLLocationManager
    private(set) var formattedAddress: String = ""
    private(set) var gpsDictionary: [String : String] = [:]
    private var locationManager: CLLocationManager?

    
    static func shared() -> GPSInfoUtil {
        if instance == nil {
            instance = GPSInfoUtil()
        }
        return instance!
    }
    
    
    //  MARK: - CLLocationManager
    
    func initializeLocationManager() {
        //Get User Location
        locationManager = CLLocationManager()
        locationManager?.delegate = self
        locationManager?.distanceFilter = CLLocationDistance(200.0) // Will notify the LocationManager every 200 meters
        locationManager?.desiredAccuracy = kCLLocationAccuracyBest
        locationManager?.requestWhenInUseAuthorization()
        locationManager?.startUpdatingLocation()
    }
    
    func startUpdatingLocation() {
        self.locationManager?.startUpdatingLocation()
        self.locationManager?.delegate = self
    }
    
    func endUpdatingLocation() {
        self.locationManager?.stopUpdatingLocation()
        self.locationManager = nil
    }
    
    func getLatitude()-> String {
        return CommonUtils.shared().getValidatedString(string: self.gpsDictionary["Latitude"])
    }
    
    func getLongitude()-> String {
        return CommonUtils.shared().getValidatedString(string: self.gpsDictionary["Longitude"])
    }
    
    func getAltitude()-> String {
        return CommonUtils.shared().getValidatedString(string: self.gpsDictionary["Altitude"])
    }
    
    func getAccuracy()-> String {
        return CommonUtils.shared().getValidatedString(string: self.gpsDictionary["Accuracy"])
    }
    
    func getSpeed()-> String {
        return CommonUtils.shared().getValidatedString(string: self.gpsDictionary["Speed"])
    }
    
    func getTimeStamp()-> String {
        return CommonUtils.shared().getValidatedString(string: self.gpsDictionary["TimeStamp"])
    }
    
    func getNetworkProvider()-> String {
        let netinfo = CTTelephonyNetworkInfo()
        let carrier = netinfo.subscriberCellularProvider
        return String(carrier?.carrierName ?? "")
    }
}

extension GPSInfoUtil: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        
        if let err = error as? CLError, err.code == .denied {
            manager.stopUpdatingLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        
        if !locations.isEmpty {
            
            let newLocation = locations[0]
            var altitude = ""
            if newLocation.verticalAccuracy > 0 {
                altitude = String(format: "%f", newLocation.altitude)
            }
            
            var speed = ""
            if newLocation.speed > 0 {
                speed = String(format: "%f", newLocation.speed)
            }
            
            var accuracy = ""
            if (newLocation.altitude > 0) {
                accuracy = String(format: "%f", newLocation.horizontalAccuracy)
            }
            
            self.gpsDictionary["Latitude"] = String(format: "%f", newLocation.coordinate.latitude)
            self.gpsDictionary["Longitude"] = String(format: "%f", newLocation.coordinate.longitude)
            self.gpsDictionary["Altitude"] = altitude
            self.gpsDictionary["Speed"] = speed
            self.gpsDictionary["Accuracy"] = accuracy
            self.gpsDictionary["TimeStamp"] = String(format: "%lld", newLocation.timestamp.timeIntervalSince1970)
            
            endUpdatingLocation()
        }
    }
}
