//
//  swift
//  Stashfin
//
//  Created by Mac on 31/01/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation

struct MenuModel {
    var title: String!
    var menuID: String!
    var imageName: String!
    var disableImageName: String!
    
    init(title: String, menuID: String, imageName: String = "") {
        self.title = title
        self.menuID = menuID
        self.imageName = imageName
        self.disableImageName = "\(imageName)_gray"
    }
}

struct ButtonModel {
    
    var buttonText: String!
    var buttonID: String!
    var buttonImage: String!
    var activeIcon: String!
    var mediumIcon: String!
    var order: Int!
    
    init(buttonText: String?, buttonID: String?, buttonImage: String?, order: Int?) {
        self.buttonText = buttonText
        self.buttonID = buttonID
        self.buttonImage = buttonImage
        self.order = order
        self.mediumIcon = buttonImage?.appendingFormat("%-12@","_medium")
        self.activeIcon = buttonImage?.appendingFormat("%-12@","_active")
    }
}

class KeyValueModel {
    var fieldName: String
    var fieldValue: String
    var isStatus: Bool = false
    var isHeading: Bool = false
    var isHyperLink: String
    
    init(field: String, value: String, isStatus: Bool = false, isHeading: Bool = false, isHyperLink: String = "") {
        self.fieldName = field
        self.fieldValue = value
        self.isStatus = isStatus
        self.isHeading = isHeading
        self.isHyperLink = isHyperLink
    }
}

class DropDown: NSObject, NSCopying {
    var id: String!
    var code: String!
    var name: String!
    var parentKey: String!
    var listDisplayValue: String!
    var lovDisplayValue: String!
    var isSelectedFlag: Bool!
    
    init(id: String? = "", code: String, name: String, parentKey: String? = "", listDisplayValue: String? = nil, lovDisplayValue: String? = nil, isSelectedFlag: Bool? = false) {
        self.id = id!
        self.code = code
        self.name = name
        self.parentKey = parentKey!
        self.isSelectedFlag = isSelectedFlag!
        
        self.listDisplayValue = listDisplayValue == nil ? name : listDisplayValue
        self.lovDisplayValue = lovDisplayValue == nil ? name : lovDisplayValue
    }
    
    func copy(with zone: NSZone? = nil) -> Any {
        return DropDown(id: id, code: code, name: name, parentKey: parentKey, listDisplayValue: listDisplayValue, lovDisplayValue: lovDisplayValue, isSelectedFlag: isSelectedFlag)
    }
}

struct KeyValueCellModel {
    var imageName : String?
    var title : String?
    var subTitle : String?
    var attributedString : NSMutableAttributedString?
}
