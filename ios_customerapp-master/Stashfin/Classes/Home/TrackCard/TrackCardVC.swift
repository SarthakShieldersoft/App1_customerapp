//
//  TrackCardVC.swift
//  Stashfin
//
//  Created by Mac New on 18/08/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class TrackView: UIView {
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var dotImage: UIImageView!
    @IBOutlet weak var lineView: UIView!
    
    func setProperties(text: NSAttributedString, iconImage: String?, lineColor: UIColor) {
        title.attributedText = text
        if lineView != nil{
            lineView.backgroundColor = lineColor
        }
        
        if let iconImage = iconImage {
            dotImage.isHidden = false
            dotImage.image = UIImage(named: iconImage)
        }
        else {
            dotImage.isHidden = true
        }
    }
}

class TrackCardVC: UIViewController {
    
    @IBOutlet weak var track1View: TrackView!
    @IBOutlet weak var track2View: TrackView!
    @IBOutlet weak var track3View: TrackView!
    @IBOutlet weak var track4View: TrackView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var hyperLinkButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var cardNotReceivedButton : UIButton!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.BLOCK_CARD_TRACK.rawValue
        handleCardNotReceivedButton()
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Track Your Card")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        buttonView.setProperties(nextBtnTitle: "Activate Card", delegate: self)
        
        showTracking(showStaticLabel: false)
        
        track1View.setProperties(text: getTrackText(line1: "Request Received", line2: "Your request for a new Stashfin Credit Line Card has been accepted. We are processsing your request."), iconImage: "tick_selected", lineColor: .lightGray)
        
        track2View.setProperties(text: getTrackText(line1: "Request Processed", line2: "\n"), iconImage: "tick_unselected", lineColor: .clear)
        
        track3View.setProperties(text: getTrackText(line1: "Card Dispatched", line2: "\n"), iconImage: "tick_unselected", lineColor: .clear)
        
        hyperLinkButton.isHidden = true
        cardNotReceivedButton.isHidden = true
        track4View.isHidden = true
        
        if StoredData.shared().isCardUnlocked(vendorType: .NEW_OLD, cardType: .Physical)
        {
            if let statusID = StoredData.shared().getShippingDetails(vendorType: .NEW_OLD)?.courier_status_id?.get(), !statusID.isEmpty
            {
                if statusID == "3" || statusID == "5"
                {
                    track1View.setProperties(text: getTrackText(line1: "Request Received", line2: "Your request for a new Stashfin Credit Line Card has been accepted. We are processsing your request."), iconImage: "tick_selected", lineColor: Color.DARK_RED)
                    
                    track2View.setProperties(text: getTrackText(line1: "Request Processed", line2: "Your request has been processed. We will be dispatching your card shortly after which the Tracking ID of the courier will be shared with you via SMS."), iconImage: "tick_selected", lineColor: .lightGray)
                    
                    track3View.setProperties(text: getTrackText(line1: "Card Dispatched", line2: ""), iconImage: "tick_unselected", lineColor: .clear)
                }
                else if statusID == "1" || statusID == "4"
                {
                    track1View.setProperties(text: getTrackText(line1: "Request Received", line2: "Your request for a new Stashfin Credit Line Card has been accepted. We are processsing your request."), iconImage: "tick_selected", lineColor: Color.DARK_RED)
                    
                    track2View.setProperties(text: getTrackText(line1: "Request Processed", line2: "Your request has been processed. We will be dispatching your card shortly after which the Tracking ID of the courier will be shared with you via SMS."), iconImage: "tick_selected", lineColor: Color.DARK_RED)
                    
                    var line2 = "Your card has been dispatched successfully"
                    
                    if let courierCompany = StoredData.shared().getShippingDetails(vendorType: .NEW_OLD)?.courier_company {
                        line2.append(" from \(courierCompany) Courier Service.")
                    }
                                        
                    if let trackingNumber = StoredData.shared().getShippingDetails(vendorType: .NEW_OLD)?.courier_tracking_number {
                        hyperLinkButton.isHidden = false
                                                
                        if let url = StoredData.shared().cardDataModel?.shipping_details?.track_url, !url.isEmpty {
                            hyperLinkButton.setButtonTextAndRightIcon(title: "Tracking ID: \(trackingNumber) ", image: "icons8-external-link")
                            hyperLinkButton.setUnderline(color:.blue, font: CustomFont.shared().GETFONT_REGULAR(16))
                        }
                        else {
                            hyperLinkButton.setTitle("Tracking ID: \(trackingNumber) ", for: .normal)
                            hyperLinkButton.setTitleColor(.black, for: .normal)
                            hyperLinkButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(16)
                        }
                    }

                    track3View.setProperties(text: getTrackText(line1: "Card Dispatched", line2: line2), iconImage: "tick_selected", lineColor: .clear)
                    
                    let fullAttributedString1 = NSMutableAttributedString()
                    
                    fullAttributedString1.append(NSAttributedString(string: "Activate your card when you receive the card.", attributes: [.font: CustomFont.shared().GETFONT_BOLD(16)]))
                    
                    track4View.setProperties(text: fullAttributedString1, iconImage: nil, lineColor: .clear)
                    track4View.isHidden = false
                }
            }
        }
        else {
            showTracking(show: false, showStaticLabel: true)
        }
    }
    
    private func handleCardNotReceivedButton() {
        if let card_not_received = StoredData.shared().cardDataModel?.card_not_received, card_not_received == "true" {
            cardNotReceivedButton.isHidden = false
            
            cardNotReceivedButton.setTitle("Haven't received your card?", for: .normal)
            cardNotReceivedButton.setUnderline()
        }
    }
    
    @IBAction private func cardNotReceivedAction(sender : UIButton) {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "RaiseRequestVC", storyboardName: Storyboard.HOME)
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
    
    @IBAction private func hyperLinkClicked() {
        if let url = StoredData.shared().cardDataModel?.shipping_details?.track_url, !url.isEmpty {
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .WEB_LINK)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
    
    private func showTracking(show: Bool = true, showStaticLabel: Bool) {
        track1View.isHidden = !show
        track2View.isHidden = !show
        track3View.isHidden = !show
        track4View.isHidden = !show
        staticLabel.isHidden = !showStaticLabel
        
        if showStaticLabel {
            staticLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
            staticLabel.textAlignment = .center
            staticLabel.text = "\n\nCard track details not found, Try later\n\n"
        }
        else {
            staticLabel.text = ""
        }
    }
    
    private func getTrackText(line1: String, line2: String) -> NSAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: line1, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        
        if !line2.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "\n\(line2)", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
        }
        
        return fullAttributedString
    }
}

extension TrackCardVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToCardsScreen()
        }
    }
}
