//
//  Elv8EMISliderView.swift
//  Stashfin
//
//  Created by Mac on 06/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


protocol Elv8EMISliderViewDelegate {
    func selectedEMIPlan(repayPlan: Elv8ModelClasses.Elv8HomeModel.PlansDetails.RepaymentPlanInfo, emiCount: Int)
}

class Elv8EMISliderView: UIView {
    @IBOutlet weak var selectNumberLabel: UILabel!
    @IBOutlet weak var noOfEMISliderView: CustomSliderView!
    
    var model: Elv8ModelClasses.SliderModel!
    private var repayPlans: [Elv8ModelClasses.Elv8HomeModel.PlansDetails.RepaymentPlanInfo]!
    
    private var delegate: Elv8EMISliderViewDelegate?
    
    private func getSliderModel() {
        var firstValue = 0
        var lastValue = 0
        var steps = 0
        
        if let first = repayPlans.first, let totalTenure = first.total_tenure, let emiTenure = first.emi_tenure, let fTotalTenure = Int(totalTenure), let fEMITenure = Int(emiTenure) {
            
            firstValue = fTotalTenure / fEMITenure
        }
        
        if let last = repayPlans.last, let totalTenure = last.total_tenure, let emiTenure = last.emi_tenure, let lTotalTenure = Int(totalTenure), let lEMITenure = Int(emiTenure) {
            
            lastValue = lTotalTenure / lEMITenure
        }
        
        if repayPlans.count >= 3 {
            let second = repayPlans[1]
            var secondValue = 0
            
            if let totalTenure = second.total_tenure, let emiTenure = second.emi_tenure, let fTotalTenure = Int(totalTenure), let fEMITenure = Int(emiTenure) {
                
                secondValue = fTotalTenure / fEMITenure
            }
            
            steps = secondValue - firstValue
        }
        else {
            steps = lastValue - firstValue
        }
        
        model = Elv8ModelClasses.SliderModel(minValue: firstValue, maxValue: lastValue, steps: steps)
    }
    
    func setProperties(repayPlanInfo: [Elv8ModelClasses.Elv8HomeModel.PlansDetails.RepaymentPlanInfo]?, delegate: Elv8EMISliderViewDelegate? = nil) {
        self.delegate = delegate
        
        if let repayPlans = repayPlanInfo, !repayPlans.isEmpty {
            self.repayPlans = repayPlans
            
            getSliderModel()
            
            selectNumberLabel.font = CustomFont.shared().GETFONT_REGULAR(13)
            selectNumberLabel.text = "Select the Number of EMIs to check different Repayment plans"
            
            noOfEMISliderView.setProperties(leftTitle: "Choose Number of EMIs", rightTitle: "\(model.minValue) EMIs", minTrackVlaue: Float(model.minValue), maxTrackVlaue: Float(model.maxValue), minTrackString: "\(model.minValue)", maxTrackString: "\(model.maxValue)", delegate: self)
            
            sliderValueChange(sliderTag: 9999, sliderValue: Int(noOfEMISliderView.slider.minimumValue), endEditing: true)
        }
    }
}

extension Elv8EMISliderView: CustomSliderViewDelegate {
    
    func sliderValueChange(sliderTag: Int, sliderValue: Int, endEditing: Bool) {
        
        let steps = Float(model.steps)
        let newStep = roundf(noOfEMISliderView.slider.value / steps)
        noOfEMISliderView.slider.value = newStep * steps
        noOfEMISliderView.setRightTitleLabel(text: "\(Int(noOfEMISliderView.slider.value)) EMIs")
        
        if endEditing {
            if repayPlans.count == 1 || model.steps == 0 {
                self.delegate?.selectedEMIPlan(repayPlan: repayPlans[0], emiCount: Int(noOfEMISliderView.slider.maximumValue))
            }
            else {
                var indexVal = 0
                
                for (index, plan) in repayPlans.enumerated() {
                    
                    if let totalTenure = plan.total_tenure, let emiTenure = plan.emi_tenure, let fTotalTenure = Int(totalTenure), let fEMITenure = Int(emiTenure) {
                        
                        let value = Int(fTotalTenure / fEMITenure)
                        
                        if value == Int(noOfEMISliderView.slider.value) {
                            indexVal = index
                            break
                        }
                    }
                }
                
                self.delegate?.selectedEMIPlan(repayPlan: repayPlans[indexVal], emiCount: Int(noOfEMISliderView.slider.value))
            }
        }
    }
}
