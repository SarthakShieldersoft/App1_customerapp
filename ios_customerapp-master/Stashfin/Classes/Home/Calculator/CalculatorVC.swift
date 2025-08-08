//
//  CalculatorVC.swift
//  Stashfin
//
//  Created by Mac Mini on 04/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class CalculatorVC: UIViewController {

    private let MaxLimitLoanAmount: Float = 500000
    private let MinLimitLoanAmount: Float = 10000
    private let MinLimitRate: Float       = 1
    private let MaxLimitRate: Float       = 60
    private let MinLimitTenure: Float     = 1
    private let MaxLimitTenure: Float     = 36
    
    @IBOutlet weak var amountStaticLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!

    @IBOutlet weak var tenureStaticLabel: UILabel!
    @IBOutlet weak var tenureLabel: UILabel!

    @IBOutlet weak var rateStaticLabel: UILabel!
    @IBOutlet weak var rateLabel: UILabel!

    @IBOutlet weak var amountSlider: UISlider!
    @IBOutlet weak var tenureSlider: UISlider!
    @IBOutlet weak var rateSlider: UISlider!

    @IBOutlet weak var emiStaticLabel: UILabel!
    @IBOutlet weak var emiLabel: UILabel!

    @IBOutlet weak var staticLabel: UILabel!

    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Loan Calculator")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {

        self.view.backgroundColor = Color.LIGHTER_GRAY

        setProperties(titleLabel: amountStaticLabel, title: "Loan Amount", valueLabel: amountLabel, slider: amountSlider, min: MinLimitLoanAmount, max: MaxLimitLoanAmount)
        setProperties(titleLabel: tenureStaticLabel, title: "Payback Period", valueLabel: tenureLabel, slider: tenureSlider, min: MinLimitTenure, max: MaxLimitTenure)
        setProperties(titleLabel: rateStaticLabel, title: "Annual Rate of Interest", valueLabel: rateLabel, slider: rateSlider, min: MinLimitRate, max: MaxLimitRate)

        emiStaticLabel.text = "EMI per month"
        emiStaticLabel.font = CustomFont.shared().GETFONT_REGULAR(16)

        emiLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(26)

        staticLabel.text = "*All calculation are based on the provided value. Actual quote may be different"
        staticLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        setAmountValue()
        setTenureValue()
        setRateValue()
        calculateExpectedEMI()
    }
    
    private func setProperties(titleLabel: UILabel, title: String, valueLabel: UILabel, slider: UISlider, min: Float, max: Float) {
        titleLabel.text = title
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        valueLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        valueLabel.textColor = Color.DARK_RED
        
        slider.thumbTintColor = Color.DARK_RED
        slider.minimumTrackTintColor = Color.DARK_RED
        slider.maximumTrackTintColor = .lightGray
        slider.minimumValue = min
        slider.maximumValue = max
    }

    @IBAction func amountSliderAction(_ sender: Any) {
        let steps: Float = 10000
        let newStep = roundf(amountSlider.value / steps)
        amountSlider.value = newStep * steps
        
        setAmountValue()
        calculateExpectedEMI()
    }
    
    @IBAction func tenureSliderAction(_ sender: Any) {
        setTenureValue()
        calculateExpectedEMI()
    }
    
    @IBAction func rateSliderAction(_ sender: Any) {
        setRateValue()
        calculateExpectedEMI()
    }
     
    private func setTenureValue() {
        tenureLabel.text = "\(Int(tenureSlider.value)) Months"
    }
     
    private func setAmountValue() {
        amountLabel.text = "\(amountSlider.value)".formatCurrency
    }
     
    private func setRateValue() {
        rateLabel.text = "\(Int(rateSlider.value)) %"
    }
    
    private func calculateExpectedEMI() {
        
        let amount = Float(amountSlider.value)
        let tenure = Float(Int(tenureSlider.value))
        let rate = Float(Int(rateSlider.value))
                
        let calculatedEMI = amount * (rate/1200) * pow(1 + (rate/1200), tenure) / (pow(1 + (rate/1200), tenure) - 1)
        
        emiLabel.text = "\(ceilf(calculatedEMI))".formatCurrency + "*"
    }
}
