//
//  ReverseOTPModel.swift
//  StashFin
//
//  Created by Kethan on 26/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation

// MARK: - Welcome
struct ReverseOTPModel: Codable {
    let status: String?
    let token_recived, mobile_match, new_user: Bool?
    let message: String?
}
