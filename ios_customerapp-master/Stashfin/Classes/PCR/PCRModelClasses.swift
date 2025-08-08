//
//  PCRModelClasses.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 16/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation

struct SubscriptionModel: Codable {
    let status: String?
    let plan: [Plan]?
    
    struct Plan: Codable {
        let duration: String?
        let description: String?
        let amount: String?
        let discount_price: String?
        let plan_id: MetadataType?
    }
}

struct PCRRowIntroModel {
    let icon: String
    let heading: String
    let description: String
}

struct PCRScoreModel: Codable {
    let score_value: String?
    let last_fetched_date: String?
    let credit_health: String?
    let report_title: String?
    let new_cibil_available: Bool?
    let remaining_refresh_days: Int?
    let active_subscriber: Bool?
}
