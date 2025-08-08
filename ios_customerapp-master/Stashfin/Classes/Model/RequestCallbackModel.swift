//
//  RequestCallbackModel.swift
//  Stashfin
//
//  Created by Kethan on 10/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation


// MARK: - RequestCallbackModel
struct RequestCallbackModel: Codable {
    let status, waitingMessage, waitingTime: String?
    
    enum CodingKeys: String, CodingKey {
        case status
        case waitingMessage = "waiting_message"
        case waitingTime = "waiting_time"
    }
}
