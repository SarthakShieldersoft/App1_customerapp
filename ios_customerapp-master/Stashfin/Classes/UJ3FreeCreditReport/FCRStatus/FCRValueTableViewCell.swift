//
//  FCRValueTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 13/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol FCRValueTableViewCellDelegate {
    func didTapOnAnalysisButton(tag: Int)
}
class FCRValueTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var headerLbl : UILabel!
    @IBOutlet  private weak var creditHealthlbl: UILabel!
    @IBOutlet  private weak var creditHealthScorelbl : UILabel!
    @IBOutlet  private weak var updateLbl : UILabel!
    @IBOutlet  private weak var dateLbl : UILabel!
    @IBOutlet  private weak var fcrScoreLbl : UILabel!
    @IBOutlet  private weak var analysisButton : UIButton!
    @IBOutlet  private weak var gradientView : GradientView!
    @IBOutlet  private weak var solidColorFillView : GradientView!
    
    var model : FCRStatusViewModel?
    var delegate : FCRValueTableViewCellDelegate?
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        self.backgroundColor = Color.DARK_RED
        let color = UIColor.white
        headerLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        headerLbl.textColor = color
        creditHealthlbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        creditHealthlbl.textColor = color
        creditHealthScorelbl.font = CustomFont.shared().GETFONT_BOLD(14)
        creditHealthScorelbl.textColor = color
        updateLbl.font = CustomFont.shared().GETFONT_REGULAR(14)
        updateLbl.textColor = color
        dateLbl.font = CustomFont.shared().GETFONT_BOLD(14)
        dateLbl.textColor = color
        fcrScoreLbl.textColor = color
        analysisButton.setRoundButtonProperties()
        analysisButton.backgroundColor = color
        analysisButton.setTitle("Analysis", for: .normal)
        analysisButton.setTitleColor(Color.DARK_RED, for: .normal)
        analysisButton.setTitleColor(Color.DARK_RED, for: .selected)
        analysisButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(14)
        analysisButton.setImage(UIImage(named: "arrow_next")?.withRenderingMode(.alwaysTemplate), for: .normal)
        analysisButton.tintColor = Color.DARK_RED
    }
    
    func configureCell(model : FCRStatusViewModel , delegate : FCRValueTableViewCellDelegate ){
        
        guard let score = model.fcrStatusModel?.score_value else {
            return
        }
        self.delegate = delegate
        self.model = model
        gradientView.setColor(colorArray: model.getHexColorArraty() , endPoint: model.convertStringToCGFloat(score: score), duration: model.convertionFormula(score: score), isSolidFill: false)
        gradientView.layoutSubviews()
        solidColorFillView.setColor(colorArray:[UIColor.white.cgColor], duration: model.convertionFormula(score: score), isSolidFill: true)
        solidColorFillView.layoutSubviews()
        incrementLabel(to: model.getIntValueForScore())
        headerLbl.text = model.fcrStatusStaticModel.headerTitle
        creditHealthlbl.isHidden = model.isCreditHealthHidden()
        creditHealthlbl.isHidden = model.isCreditHealthHidden()
        creditHealthlbl.text = "Credit Health"
        creditHealthScorelbl.text = model.fcrStatusModel?.credit_health
        updateLbl.isHidden = model.isLastUpdatedDate()
        dateLbl.isHidden = model.isLastUpdatedDate()
        updateLbl.text = "Updated on"
        dateLbl.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: model.fcrStatusModel?.last_updated_date)
    }
    
    func incrementLabel(to endValue: Int) {
        let score = String(endValue)
        let duration: Double = 1.3 * (model?.convertionFormula(score: score) ?? 0.0)
        DispatchQueue.global().async {
            for i in 0 ..< (endValue + 1) {
                let sleepTime = UInt32(duration/Double(endValue) * 1000000.0)
                usleep(sleepTime)
                DispatchQueue.main.async { [weak self] in
                    self?.fcrScoreLbl.attributedText = self?.model?.makeAttributedString(firstString: "\(i)" , secondString: "\n Powered by Equifax")
                }
            }
        }
    }
    
    
    @IBAction func didTapOnAnalysisButton(_ sender: UIButton) {
        delegate?.didTapOnAnalysisButton(tag: sender.tag)
    }
}
