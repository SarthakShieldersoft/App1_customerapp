//
//  AttributedStringExtension.swift
//  Stashfin
//
//  Created by Mac on 29/11/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import Foundation
import UIKit

extension NSMutableAttributedString {
    
    @discardableResult func attributedText(_ text: String, color: UIColor = .black, font: UIFont = CustomFont.shared().GETFONT_REGULAR(16)) -> NSMutableAttributedString {
        let attrs: [NSAttributedString.Key: Any] = [.foregroundColor: color, .font: font]
        let boldString = NSAttributedString(string:text, attributes: attrs)
        append(boldString)
        return self
    }
    
    func addLineSpacing(spacing: CGFloat = 8.0) {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = spacing
        self.addAttribute(.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, self.length))
    }
    
    func addParagraphSpacing(spacing: CGFloat = 8.0) {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.paragraphSpacing = spacing
        self.addAttribute(.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, self.length))
    }
    
    func getLOVAttributedText(line1: String, line2: String) -> NSMutableAttributedString {
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = 28
        
        var attrs: [NSAttributedString.Key: Any] = [.font: CustomFont.shared().GETFONT_REGULAR(14), .foregroundColor: UIColor.gray]
        var normalString = NSAttributedString(string:"\(line1)\n", attributes: attrs)
        self.append(normalString)
        
        attrs = [.font: CustomFont.shared().GETFONT_REGULAR(19), .foregroundColor: UIColor.darkGray, NSAttributedString.Key.paragraphStyle: paragraphStyle]
        normalString = NSAttributedString(string:"\(line2)", attributes: attrs)
        self.append(normalString)
        
        return self
    }
    
    func makeAttributedString(stringFirst: String, attributesDict1: [NSAttributedString.Key : Any], stringSecond: String, attributesDict2: [NSAttributedString.Key: Any])-> NSMutableAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: stringFirst, attributes: attributesDict1))
        fullAttributedString.append(NSAttributedString(string: stringSecond, attributes:attributesDict2))
        return fullAttributedString
    }
    
    func underline(term: String) {
        
        guard let underlineRange = string.range(of: term) else {
            return
        }
        
        let startPosition = string.distance(from: term.startIndex, to: underlineRange.lowerBound)
        let nsrange = NSRange(location: startPosition, length: term.count)
        
        addAttribute(
            .underlineStyle,
            value: NSUnderlineStyle.single.rawValue,
            range: nsrange)
    }
    
}

extension NSAttributedString {
    
    func widthOfString() -> CGFloat {
        return self.size().width
    }
}

extension String {
    
    func formatCardNumber() -> String {
        var result = ""
        
        for index in stride(from: 0, to: self.count, by: 1)
        {
            if index != 0 && index % 4 == 0 && index < self.count {
                result += " "
            }
            if index < self.count {
                result.append(Array(self)[index])
            }
        }
        return result
    }
    
    func imageFromBase64() -> UIImage? {
        guard let data = Data(base64Encoded: self) else { return nil }
        return UIImage(data: data)
    }
    
    func hmac() -> String {
        let key: String = "c67a0844433cd8f543373638fe9372835f0131935e3b4936a3a393aa19aa0bd6"
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        CCHmac(CCHmacAlgorithm(kCCHmacAlgSHA256), key, key.count, self, self.count, &digest)
        let data = Data(bytes: digest)
        return data.map { String(format: "%02hhx", $0) }.joined()
    }
    
    func isBetweenDate(startDate:String, endDate:String) -> Bool
    {
        if let date = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: self), let start = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: startDate), let end = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: endDate)
        {
            return date.isBetween(startDate: start, endDate: end)
        }
        else {
            return false
        }
    }
    
    func widthOfString(usingFont font: UIFont) -> CGFloat {
        let fontAttributes = [NSAttributedString.Key.font: font]
        let size = self.size(withAttributes: fontAttributes)
        return size.width
    }
    
    func heightOfStringWithWidth(width: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [NSAttributedString.Key.font: font], context: nil)
        return boundingBox.height
    }
    
    var isValidPhone: Bool {
        let phone = NSPredicate(format:"SELF MATCHES %@", "^[5-9]\\d{9}$")
        return phone.evaluate(with: self)
    }
    
    var isValidEmail: Bool {
        let email = NSPredicate(format:"SELF MATCHES %@", "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}")
        return email.evaluate(with: self)
    }
    
    var isNumeric: Bool {
        let allowedCharacters = CharacterSet(charactersIn:"0123456789")
        let characterSet = CharacterSet(charactersIn: self)
        return allowedCharacters.isSuperset(of: characterSet)
    }
    
    func validateStringWithRegex(regx: String) ->Bool {
        do {
            let regex = try NSRegularExpression(pattern: regx, options: .caseInsensitive)
            let matches = regex.numberOfMatches(in: self, options: [], range: NSRange(location: 0, length: self.count))
            return matches > 0
        }
        catch {
            return false
        }
    }
    
    var validateName: Bool {
        let str = NSPredicate(format:"SELF MATCHES %@", "^[a-zA-Z .]{1,100}$")
        return str.evaluate(with: self)
    }
    
    var validateAmountString: Bool {
        let str = NSPredicate(format:"SELF MATCHES %@", "^[0-9]*((\\.|,)[0-9]{0,2})?$")
        return str.evaluate(with: self)
    }
    
    var getReverseString: String {
        return String(self.reversed())
    }
    
    var formatCurrency: String {
        
        if let number = Double(self) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.locale = Locale(identifier: "en_IN")
            formatter.currencySymbol = Constants.CURRENCY_SYMBOL
            
            if let str = formatter.string(from: number as NSNumber) {
                return str.replacingOccurrences(of: ".00", with: "")
            }
            return  ""
        }
        return ""
    }
    
    var formatAmountDouble: String {
        if let number = Double(self) {
            let numberFormatter = NumberFormatter()
            numberFormatter.maximumFractionDigits = Int.max
            return numberFormatter.string(from: NSNumber(value: number)) ?? ""
        }
        return ""
    }
    
    var isUrl: Bool {
        return self.validateStringWithRegex(regx: "https?:\\/\\/[\\S]+")
    }
    
    func isMinLength(length: Int)-> Bool {
        return self.count >= length
    }
    
    func isMaxLength(length: Int)-> Bool {
        return self.count <= length
    }
    
    func isMinLength(min: Int, max: Int)-> Bool {
        return isMinLength(length: min) && isMaxLength(length: max)
    }
    
    var isValidUPI: Bool {
        return self.validateStringWithRegex(regx: "^[\\w.-]+@[\\w.-]+$")
    }
    var isAlphanumeric: Bool {
        return self.validateStringWithRegex(regx: "^[a-zA-Z0-9]*$")
    }
    
    var validatePAN: Bool {
        return self.validateStringWithRegex(regx: "^[A-Za-z]{5}[0-9]{4}[A-Za-z]$")
    }
    
    var validateTAN: Bool {
        return self.validateStringWithRegex(regx: "^[A-Z]{4}[0-9]{5}[A-Z]$")
    }
    
    var isCapsAlphabetic: Bool {
        return self.validateStringWithRegex(regx: "^[A-Z ]*$")
    }
    
    var isAlphabetic: Bool {
        return self.validateStringWithRegex(regx: "^[a-zA-Z]*$")
    }
    
    var isAlphabeticAndSpace: Bool {
        return self.validateStringWithRegex(regx: "^[a-zA-Z ]*$")
    }
    
    //Note - If you want to allow - put it in last as it represents range while used in middle
    var isCharSpecial: Bool {
        return self.validateStringWithRegex(regx: "^[a-zA-Z ,/()@*^%$#.!_=+{}\\[]:;'?&amp;-]*$")
    }
    
    var isAlphanumericAndSpace: Bool {
        return self.validateStringWithRegex(regx: "^[a-zA-Z0-9 ]*$")
    }
    
    var isAlphanumericSpecial: Bool {
        return self.validateStringWithRegex(regx: "^[\\ _.a-zA-Z0-9-]*$")
    }
    var isAlphanumericOnly: Bool {
        return self.validateStringWithRegex(regx: "^[\\ _.a-zA-Z0-9-]")
    }


    var isValidPassword: Bool {
        let passwordRegex = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[ !\"\\\\#$%&'\\(\\)\\*+,\\-\\./:;<=>?@\\[\\]^_`\\{|\\}~])[A-Za-z\\d !\"\\\\#$%&'\\(\\)\\*+,\\-\\./:;<=>?@\\[\\]^_`\\{|\\}~]{8,}"
        
        return self.validateStringWithRegex(regx: passwordRegex)
    }
    
    var hasBothCases: Bool {
        return self.validateStringWithRegex(regx: "^.*(?=.*?[a-z])(?=.*?[A-Z]).+$")
    }
    
    var isPhoneNumber: Bool {
        let types: NSTextCheckingResult.CheckingType = [.phoneNumber]
        do {
            let detector = try NSDataDetector(types: types.rawValue)
            
            return detector.numberOfMatches(in: self, options: [], range: NSRange(location: 0, length: self.count)) > 0
        }
        catch {
            return false
        }
    }
    
    var isDigit: Bool {
        let alphaNums = CharacterSet.decimalDigits
        let inStringSet = CharacterSet.init(charactersIn: self)
        return alphaNums.isSuperset(of: inStringSet)
    }
    
    var formatString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.groupingSeparator = NSLocale.current.groupingSeparator
        formatter.groupingSize = 3
        formatter.alwaysShowsDecimalSeparator = false
        formatter.usesGroupingSeparator = true
        
        if let number = Double(self) {
            return formatter.string(from: number as NSNumber) ?? ""
        }
        return ""
    }
    
    func htmlAttributedString() -> NSAttributedString? {
        guard let data = self.data(using: String.Encoding.utf16, allowLossyConversion: false) else { return nil }
        guard let html = try? NSMutableAttributedString(
            data: data,
            options: [NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html],
            documentAttributes: nil) else { return nil }
        return html
    }
    
    
    var containsNumbers: Bool
    {
        return self.filter { ("0"..."9").contains($0)}.count > 0
    }
    
    func setUnderLine(color : UIColor , font : UIFont) -> NSAttributedString {
        
        let attributedStringNormal = NSAttributedString(string: self , attributes:[
            .foregroundColor    : color,
            .underlineStyle     : 1.0,
            .font               : font
        ])
        
        return attributedStringNormal
    }

    var isValidURL: Bool {
        let detector = try! NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        if let match = detector.firstMatch(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count)) {
         // it is a link, if the match covers the whole string
         return match.range.length == self.utf16.count
        } else {
         return false
        }
       }
    
}


