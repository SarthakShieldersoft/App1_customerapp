//
//  StashfinTests.swift
//  StashfinTests
//
//  Created by Kshitij Negi on 30/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import XCTest
@testable import Stashfin

class StashfinTests: XCTestCase {

    var model  = FCRSelectionViewModel()
    
    override func setUpWithError() throws {

    }

    override func tearDownWithError() throws {
    }

    func testDidSelectRowAtIndexPath() throws {
        model.didSelectRowAt(selectedIndex: 1)
        XCTAssertTrue(model.dataModelArray[1].isSelected == true)
    }
    
    func testNumberOfRowsInSection() throws {
        XCTAssertTrue(model.numberOfRowsInSection() == 2)
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        measure {
            // Put the code you want to measure the time of here.
        }
    }
}
