//
//  BarcodeData.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/07/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
class BarcodeData {
    var uid: String?
    var name: String?
    var gender: String?
    var yob: String?
    var co: String?
    var loc: String?
    var house: String?
    var street: String?
    var vtc: String?
    var po: String?
    var dist: String?
    var subdist: String?
    var state: String?
    var pc: String?
    var dob: String?
    var lm : String?
    
    init?(dictionary: [String : String]) {
        
        self.uid = dictionary["uid"]
        self.name = dictionary["name"]
        self.gender = dictionary["gender"]
        self.yob = dictionary["yob"]
        self.house = dictionary["house"]
        self.street = dictionary["street"]
        self.co = dictionary["co"]
        self.loc = dictionary["loc"]
        self.vtc = dictionary["vtc"]
        self.po = dictionary["po"]
        self.dist = dictionary["dist"]
        self.subdist = dictionary["subdist"]
        self.state = dictionary["state"]
        self.pc = dictionary["pc"]
        self.dob = dictionary["dob"]
        self.lm = dictionary["lm"]
        
        
    }
}

class MyParser: NSObject {
    var parser: XMLParser
    
    var barcodes = [BarcodeData]()
    
    init(xml: String) {
        parser = XMLParser(data: xml.data(using: String.Encoding.utf8)!)
        super.init()
        parser.delegate = self
    }
    
    func parseXML() -> [BarcodeData] {
        parser.parse()
        return barcodes
    }
    
}

extension MyParser: XMLParserDelegate {
    
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String]) {
        
        if elementName == "PrintLetterBarcodeData" {
            
            if let barcode = BarcodeData(dictionary: attributeDict) {
                barcodes.append(barcode)
            }
        }
    }
}
