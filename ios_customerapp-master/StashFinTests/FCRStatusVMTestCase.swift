//
//  FCRStatusVMTestCase.swift
//  StashfinTests
//
//  Created by Kshitij Negi on 04/06/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import XCTest
@testable import Stashfin

class FCRStatusVMTestCase: XCTestCase {
    
    var model = FCRStatusViewModel()
    
    override func setUpWithError() throws {
          testCallFCRScore()
    }
    
    override func tearDownWithError() throws {
        
    }
    
    func testCallFCRScore() {
//        let expecation = self.expectation(description: "response received successfully")
        model.getFreeCreditReport { isSuccess in
            XCTAssertNotNil(isSuccess)
            XCTAssertTrue(isSuccess)
//            expecation.fulfill()
        }
//        waitForExpectations(timeout: 5, handler: nil)
    }
    
    func testConvertStringToCGFloat() {
        XCTAssertTrue(model.convertStringToCGFloat(score: "600") == 0.5)
        
    }

    func testConvertionFormula(){
        XCTAssert(model.convertionFormula(score: "600") == 0.5)
    }
    
    func testGetIntValueForScore(){
        XCTAssertTrue(model.getIntValueForScore() == 600)
    }
    
    func testIsCreditHealth(){
        XCTAssertTrue(model.isCreditHealthHidden() == false)
    }
    
    func testIsLastUpdateDate(){
        XCTAssertTrue(model.isLastUpdatedDate() == false)
    }
    
    
    func testCallChangeCreditLineCard(){
        model.CallChangeProductToCreditLineCard { isSuccess in
            XCTAssertNotNil(isSuccess)
            XCTAssertTrue(isSuccess)
        }
    }
    
    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }
    
}
