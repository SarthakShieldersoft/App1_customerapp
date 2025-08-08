//
//  ScratchCardViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 02/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ScratchCardViewController: UIViewController {

    @IBOutlet private weak var collectionView : UICollectionView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "My Scratch Cards", showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: true, showReferIcon: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "My Scratch Cards", showBack: true, uppercasedTitle: false)
        }

    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().journeyHeaderView{
            header.isHidden = true
        }
    }

    func doInitialConfigurations(){
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.reloadData()
    }
    
}

extension ScratchCardViewController : UICollectionViewDelegate , UICollectionViewDataSource  , UICollectionViewDelegateFlowLayout{
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 6
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ScratchCardCollectionViewCell", for: indexPath) as! ScratchCardCollectionViewCell
        cell.setProperties()
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let padding: CGFloat = 30
        let collectionViewSize = collectionView.frame.size.width - padding
        return CGSize(width: collectionViewSize/2, height: collectionViewSize/2)

    }
}
