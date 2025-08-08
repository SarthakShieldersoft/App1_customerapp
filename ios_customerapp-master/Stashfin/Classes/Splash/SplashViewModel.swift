//
//  SplashViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/06/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
import Bond

class SplashViewModel {
    var statusAnimationName = Observable<String>("stashfin_splash_screen")
    
    func getStatusBarHeader(){
        CommonHandler.shared().setStatusBarHeader()
    }
    
    func checkLoggedInStatusAndMove() {
        
#if STASHFIN
        if !UserDefaults.standard.bool(forKey: UserDefaultKey.SEEN_INTRO) {
            CommonHandler.shared().showIntroView()
            return
        }
#endif

        CommonHandler.shared().handleLoginFromSplash()
        
        getDataFromServer()
    }
    
    private func getDataFromServer() {
        Webservices.shared().getStateFromServer()
        Webservices.shared().getCityFromServer { isSuccess in }
    }
    
}

extension SplashViewModel {
    
    class RuntimeClass {
       @objc dynamic func runtimeModifiedFunction()-> Int {
           return 1
       }
    }

    func checkStatus() {
        //Reference:: https://github.com/securing/IOSSecuritySuite
        
        // Runtime Check
        let test = RuntimeClass.init()
        _ = test.runtimeModifiedFunction()
        let dylds = ["UIKit"]
        let amIRuntimeHooked = IOSSecuritySuite.amIRuntimeHooked(dyldWhiteList: dylds, detectionClass: RuntimeClass.self, selector: #selector(RuntimeClass.runtimeModifiedFunction), isClassMethod: false)
        let amITampered = IOSSecuritySuite.amITampered([.bundleID(CommonUtils.shared().getValidatedString(string: Bundle.main.bundleIdentifier))]).result
        
        //On Jailbreak device we get -
        //Unexpected Launcher?: IOSSecuritySuite.isParentPidUnexpected() = false
        //Debugged?: IOSSecuritySuite.amIDebugged() = false
        //Am I runtime hooked: amIRuntimeHooked = false (when shadow is not enabled)
        //Am I runtime hooked: amIRuntimeHooked = true (when shadow is enabled)

        //when we install app via XCode on Non Jail break device we get
        //Unexpected Launcher?: IOSSecuritySuite.isParentPidUnexpected() = true
        //Debugged?: IOSSecuritySuite.amIDebugged() = true
        //Am I runtime hooked: amIRuntimeHooked = true
        
        if IOSSecuritySuite.amIJailbrokenWithFailMessage().jailbroken || IOSSecuritySuite.amIReverseEngineered() || amITampered || (!IOSSecuritySuite.amIDebugged() && amIRuntimeHooked) {
            CommonAlert.shared().showAlert(message: "Sorry! your device is jailbroken. You can no longer use this application.", okAction: { _ in
                exit(-1)
            })
        }
    }
}
