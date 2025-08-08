//
//  ThankYouVC.swift
//  Stashfin
//
//  Created by Mac on 20/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

public typealias onButtonCallback = () -> ()

public struct TYOptions { // The structure used to display the controller
    public var title: String!
    public var subtitle: NSMutableAttributedString!
    public var buttonTitle: String!
    public var logoImage: String!
    public var showJourneyHeader: Bool?
    public var nextButtonWidthMultiplier: CGFloat?
    public var onButtonAction: onButtonCallback?
    public init() {}
}

class ThankYouVC: UIViewController {
    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var options: TYOptions!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        //If coming from journey LandingPage THANK_YOU or THANK_YOU_LOC set header icons
        //else coming from Bill Payment - don't show headerHomeView
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
            
            if let showHeader = self.options.showJourneyHeader {
                header.isHidden = !showHeader
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }

    func setData(config: TYOptions) {
        self.options = config
    }
    
    private func setupView() {
        if self.options.logoImage.contains(".gif") {
            if let url = Bundle.main.url(forResource: self.options.logoImage.replacingOccurrences(of: ".gif", with: ""), withExtension: "gif") {
                do {
                    logoImageView.image = UIImage.sd_animatedGIF(with: try Data(contentsOf: url, options: []))
                }
                catch {}
            }
        }
        else {
            logoImageView.image = UIImage(named: self.options.logoImage)
        }
        
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(26)
        
        headingLabel.text = self.options.title
        
        if let attributedSubtitle = self.options.subtitle {
            descriptionLabel.attributedText = attributedSubtitle
        }
        
        headingLabel.textColor = Color.DARK_BLUE
        
        if let buttonTitle = self.options.buttonTitle, !buttonTitle.isEmpty {
            buttonView.setProperties(nextBtnTitle: self.options.buttonTitle, delegate: self)
            
            if let multiplier = self.options.nextButtonWidthMultiplier {
                self.buttonView.updateWidthConstraint(multiplier: multiplier)
            }
        }
        else {
            buttonView.isHidden = true
        }
    }
}

extension ThankYouVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.options.onButtonAction?()
    }
}
