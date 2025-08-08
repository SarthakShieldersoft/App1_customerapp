//
//  EmojiEncoder.swift
//  Stashfin
//
//  Created by Mac Mini on 17/12/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class EmojiEncoder: NSObject {
    
    private static var instance: EmojiEncoder?
    static func shared() -> EmojiEncoder{
        if instance == nil {
            instance = EmojiEncoder()
        }
        return instance!
    }
    
    func getEmojiIconString(emojiCodes: String) -> String {
        var emojiString = ""
        for emoji in emojiCodes.components(separatedBy: ",") {
            emojiString.append(getEmojiIconFrom(code: emoji))
        }
        return emojiString
    }
    
    func getEmojiIconFrom(code: String) -> String {
        switch code {
        case "e1":
            return "😀"
        case "e2":
            return "😃"
        case "e3":
            return "😄"
        case "e4":
            return "😁"
        case "e5":
            return "😆"
        case "e6":
            return "😅"
        case "e7":
            return "🤣"
        case "e8":
            return "😂"
        case "e9":
            return "🙂"
        case "e10":
            return "🙃"
        case "e11":
            return "😉"
        case "e12":
            return "😊"
        case "e13":
            return "😇"
        case "e14":
            return "🥰"
        case "e15":
            return "😍"
        case "e16":
            return "🤩"
        case "e17":
            return "😋"
        case "e18":
            return "😛"
        case "e19":
            return "😜"
        case "e20":
            return "🤪"
        case "e21":
            return "😝"
        case "e22":
            return "🤑"
        case "e23":
            return "🤗"
        case "e24":
            return "🤭"
        case "e25":
            return "🤫"
        case "e26":
            return "🤔"
        case "e27":
            return "🤐"
        case "e28":
            return "🤨"
        case "e29":
            return "😐"
        case "e30":
            return "😑"
        case "e31":
            return "😶"
        case "e32":
            return "😶‍🌫️"
        case "e33":
            return "😏"
        case "e34":
            return "🙄"
        case "e35":
            return "🤠"
        case "e36":
            return "🥳"
        case "e37":
            return "😺"
        case "e38":
            return "💙"
        case "e39":
            return "🖤"
        case "e40":
            return "🤎"
        case "e41":
            return "💫"
        case "e42":
            return "💬"
        case "e43":
            return "💣"
        case "e44":
            return "👁️‍🗨️"
        case "e45":
            return "🗨"
        case "e46":
            return "🗯"
        case "e47":
            return "💭"
        case "e48":
            return "💤"
        case "e49":
            return "👋"
        case "e50":
            return "👉"

        default:
            return ""
        }
    }
}
