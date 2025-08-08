//
//  NotificationService.swift
//  NSExtension
//
//  Created by Mac New on 10/12/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UserNotifications
import Firebase

class NotificationService: UNNotificationServiceExtension {

    var contentHandler: ((UNNotificationContent) -> Void)?
    var bestAttemptContent: UNMutableNotificationContent?

    override func didReceive(_ request: UNNotificationRequest, withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {
        self.contentHandler = contentHandler
        bestAttemptContent = (request.content.mutableCopy() as? UNMutableNotificationContent)
        
        if let bestAttemptContent = bestAttemptContent {
            // Modify the notification content here...
            
            if let titleEmoji = bestAttemptContent.userInfo["gcm.notification.title_emoji"] as? String {
                bestAttemptContent.title = bestAttemptContent.title + " " + EmojiEncoder.shared().getEmojiIconString(emojiCodes: titleEmoji)
            }
            
            if let bodyEmoji = bestAttemptContent.userInfo["gcm.notification.body_emoji"] as? String {
                bestAttemptContent.body = bestAttemptContent.body + " " + EmojiEncoder.shared().getEmojiIconString(emojiCodes: bodyEmoji)
            }
            
            Messaging.serviceExtension().populateNotificationContent(bestAttemptContent, withContentHandler: contentHandler)
        }
    }
    
    override func serviceExtensionTimeWillExpire() {
        // Called just before the extension will be terminated by the system.
        // Use this as an opportunity to deliver your "best attempt" at modified content, otherwise the original push payload will be used.
        if let contentHandler = contentHandler, let bestAttemptContent =  bestAttemptContent {
            contentHandler(bestAttemptContent)
        }
    }
}
