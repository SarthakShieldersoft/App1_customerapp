//
//  UploadedDocModel.swift
//  Stashfin
//
//  Created by Mac Mini on 24/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import Foundation

class DocumentModelClasses {
    
    struct UploadedDocModel: Codable {
        
        let gst_status: Int?
        let itr_status: Int?
        let profile_pic_status: Int?
        let permanent_status: Int?
        let bank_statement_status: Int?
        let address_proof_required: Int?
        let salary_slip: Bool?
        let canteen_card: Bool?
        let docs: Docs?
        let docs_selected_sub_ids: DocsSelectedSubIDs?
        let other_selected_docs: [OtherSelectedDocs]?
        let id_proof_document_types: [IDProofDocs]?
        let address_proof_document_types: [AddressProofDocs]?
        let restrict_liveliness_tasks: Bool?

        struct IDProofDocs: Codable {
            let document_name: String?
            let id: Int?
        }

        struct AddressProofDocs: Codable {
            let document_name: String?
            let id: String?
        }
        
        struct OtherSelectedDocs: Codable {
            let document_name: String?
            let id: String?
            let document_path: String?
            let document_status: String?
            let document_id: String?
            let bank_id: String?
        }
        
        struct Docs: Codable {
            let pan_proof: String?
            let id_proof: String?
            let address_proof: String?
            let income_tax_return: String?
            let income_tax_return2: String?
            let salary_slip1: String?
            let salary_slip2: String?
            let salary_slip3: String?
            let salary_slip: Bool?
            let canteen_card: Bool?
            let signature: String?
            let dcb_form: String?
            let change_signature: String?
            let profile_pic: String?
        }
        
        struct DocsSelectedSubIDs: Codable {
            let address_proof_id: String?
            let id_proof_id: String?
        }
        
        let ovd_id: String?
        let ovd_number: String?
        let status: String?
        let message: String?
        let show_banking_proof: Int?
        let landing_page: String?
        let stasheasy_site: String?
        let ovd_id_name: String?
    }
    
}
