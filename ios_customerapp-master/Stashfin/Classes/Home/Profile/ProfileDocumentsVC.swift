//
//  ProfileDocumentsVC.swift
//  Stashfin
//
//  Created by Mac on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ProfileDocumentsVC: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    private let SECTION_STATIC1 = "Add Document"
    private let SECTION_STATIC2 = "Add Signature"
    
    private var pManager: PhotoManager?
    private var dataArr = [DocumentUploadModel]()
    private var profileData: [String : Any]?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        collectionView.register(UINib(nibName: String(describing: ProfileDocumentCVCell.self), bundle: Bundle.main), forCellWithReuseIdentifier: "ProfileDocumentCVCell")
        
        self.setDocumentsList()
    }
    
    func setData(data: [String : Any]?) {
        self.profileData = data
    }
    
    private func setDocumentsList() {
        
        if let docsDetails = self.profileData?["docs"] as? [String : String] {
            if let dcb = docsDetails["dcb_form"], !dcb.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.OTHER, documentTitleName: "DCB Form", documentImg: CommonUtils.shared().getValidatedString(string: dcb)))
            }
            
            if let pan = docsDetails["pan_proof"], !pan.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.PAN_PROOF, documentTitleName: "PAN Card", documentImg: CommonUtils.shared().getValidatedString(string: pan)))
            }
            
            if let id_proof = docsDetails["id_proof"], !id_proof.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.ID_PROOF, documentTitleName: "ID Card", documentImg: CommonUtils.shared().getValidatedString(string: id_proof)))
            }
            
            if let address_proof = docsDetails["address_proof"], !address_proof.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.ADDRESS_PROOF, documentTitleName: "Address Proof", documentImg: CommonUtils.shared().getValidatedString(string: address_proof)))
            }
            
            if let itr1 = docsDetails["income_tax_return"], !itr1.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.ITR1, documentTitleName: "ITR 1", documentImg: CommonUtils.shared().getValidatedString(string: itr1)))
            }
            
            if let itr2 = docsDetails["income_tax_return2"], !itr2.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.ITR2, documentTitleName: "ITR 2", documentImg: CommonUtils.shared().getValidatedString(string: itr2)))
            }
            
            if let empID = docsDetails["employee_id"], !empID.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.EMP_ID, documentTitleName: "Employee Id", documentImg: CommonUtils.shared().getValidatedString(string: empID)))
            }
            
            if let salary_slip1 = docsDetails["salary_slip1"], !salary_slip1.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.SAL_SLIP1, documentTitleName: "Salary Slip 1", documentImg: CommonUtils.shared().getValidatedString(string: salary_slip1)))
            }
            
            if let salary_slip2 = docsDetails["salary_slip2"], !salary_slip2.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.SAL_SLIP2, documentTitleName: "Salary Slip 2", documentImg: CommonUtils.shared().getValidatedString(string: salary_slip2)))
            }
            
            if let salary_slip3 = docsDetails["salary_slip3"], !salary_slip3.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.SAL_SLIP3, documentTitleName: "Salary Slip 3", documentImg: CommonUtils.shared().getValidatedString(string: salary_slip3)))
            }
            
            if let ofcID = docsDetails["office_id"], !ofcID.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.OFFICE_ID, documentTitleName: "Office Id", documentImg: CommonUtils.shared().getValidatedString(string: ofcID)))
            }
            
            if let signature = docsDetails["signature"], !signature.isEmpty {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.SIGNATURE, documentTitleName: "Signature", documentImg: CommonUtils.shared().getValidatedString(string: signature)))
            }
        }
        
        if let otherDocsDetails = self.profileData?["other_selected_docs"] as? [[String : String]], !otherDocsDetails.isEmpty {
            
            for item in otherDocsDetails {
                dataArr.append(DocumentUploadModel(documentField: UploadDocumentID.OTHER, documentTitleName: CommonUtils.shared().getValidatedString(string: item["document_name"]), documentImg: CommonUtils.shared().getValidatedString(string: item["document_path"])))
            }
        }
        
        dataArr.append(DocumentUploadModel(documentField: SECTION_STATIC1, documentTitleName: SECTION_STATIC1, placeholderImg: "add_new_icon"))
        
        if let docsDetails = self.profileData?["docs"] as? [String : String], docsDetails["change_signature"] == "1" {
            dataArr.append(DocumentUploadModel(documentField: SECTION_STATIC2, documentTitleName: SECTION_STATIC2, placeholderImg: "add_new_icon"))
        }
        
        collectionView.reloadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Documents", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
}

extension ProfileDocumentsVC: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataArr.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProfileDocumentCVCell", for: indexPath) as! ProfileDocumentCVCell
        
        let model = dataArr[indexPath.row]
        cell.setData(dataObj: model)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = collectionView.bounds.width/2
        return CGSize(width: width, height: width)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return .zero
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let model = dataArr[indexPath.row]
        
        if model.documentField == SECTION_STATIC1 {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "DocumentDetailVC", storyboardName: Storyboard.USERJ2), animated: true)
            
            // Delay execution of block
            // Remove ProfileDocumentsVC from navigation stack after delay so that when user moves to DocumentDetailVC and click back button, user lands on First screen
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                DispatchQueue.main.async {
                    if let vc = CommonUtils.shared().getSpecificVC(targetClass: ProfileDocumentsVC.self, navController: CommonHandler.shared().homeNavController), let index = CommonHandler.shared().homeNavController.viewControllers.firstIndex(of: vc)
                    {
                        CommonHandler.shared().homeNavController.viewControllers.remove(at: index)
                    }
                }
            }
        }
        else if model.documentField == SECTION_STATIC2 {
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SignatureIntroVC", storyboardName: Storyboard.USERJ2), animated: true)
        }
        else {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "DocumentViewerVC") as? DocumentViewerVC {
                let model = dataArr[indexPath.row]

                vc.setData(url: model.documentImg, title: model.documentTitleName)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
    }
}
