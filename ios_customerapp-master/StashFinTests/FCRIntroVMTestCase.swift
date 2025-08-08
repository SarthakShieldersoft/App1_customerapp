//
//  FCRIntroVMTestCase.swift
//  StashfinTests
//
//  Created by Kshitij Negi on 03/06/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import XCTest
@testable import Stashfin

class FCRIntroVMTestCase: XCTestCase {

    var model  = FCRIntroViewModel()
    
    override func setUpWithError() throws {
        
    }

    override func tearDownWithError() throws {

    }

    func testGetNumberOfSection() throws {
      XCTAssertTrue(model.getNumberOfSections() == 3)
    }

    func testGetNumberOfRowsInSection() throws {
        XCTAssertTrue(model.getNumberOfRows(section: 0) == 1)
        XCTAssertTrue(model.getNumberOfRows(section: 1) == 4)
        XCTAssertTrue(model.getNumberOfRows(section: 2) == 1)
    }
    
    func testSaveData() throws {
        model.saveData()
        XCTAssertTrue(StoredData.shared().isFCR == true)
    }
    
    func testPerformanceExample() throws {
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

}
