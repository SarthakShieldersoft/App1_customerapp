//
//  CustomSliderView.swift
//  Stashfin
//
//  Created by Mac on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol CustomSliderViewDelegate {
    func sliderValueChange(sliderTag: Int, sliderValue: Int, endEditing: Bool)
}

class CustomSliderView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var leftTitleLabel: UILabel!
    @IBOutlet weak var rightTitleLabel: UILabel!
    @IBOutlet weak var minTarckValueLabel: UILabel!
    @IBOutlet weak var maxTarckVlaueLabel: UILabel!
    @IBOutlet weak var slider: UISlider!
    
    private var delegate: CustomSliderViewDelegate?
    private var sliderTag: Int!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomSliderView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(leftTitle: String, rightTitle: String, minTrackVlaue: Float, maxTrackVlaue: Float, minTrackString: String, maxTrackString: String, delegate: CustomSliderViewDelegate, tag: Int = 9999) {
        
        self.delegate = delegate
        self.sliderTag = tag
        
        slider.setThumbImage( UIImage(named: "sliderthumb"), for: .normal)
        slider.tintColor = Color.DARK_RED
        slider.minimumValue = minTrackVlaue
        slider.maximumValue = maxTrackVlaue
        
        self.leftTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        self.rightTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        self.minTarckValueLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        self.maxTarckVlaueLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        self.leftTitleLabel.text = leftTitle
        self.rightTitleLabel.text = rightTitle
        self.minTarckValueLabel.text = minTrackString
        self.maxTarckVlaueLabel.text = maxTrackString
        
        slider.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)
    }
    
    func setRightTitleLabel(text: String) {
        self.rightTitleLabel.text = text
    }
    
    func setMinTrackTitleLabel(text: String) {
        self.minTarckValueLabel.text = text
    }
    
    func setMaxTrackTitleLabel(text: String) {
        self.maxTarckVlaueLabel.text = text
    }
    
    func setSliderValue(value: Float) {
        slider.value = value
    }
    
    func getSliderValue() -> Float {
        return slider.value
    }
    
    @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        if let touchEvent = event.allTouches?.first {
            switch touchEvent.phase {
            case .began:
                // handle drag began
                break
            case .moved:
                // handle drag moved
                delegate?.sliderValueChange(sliderTag: sliderTag, sliderValue: Int(slider.value), endEditing: false)
                break
            case .ended:
                // handle drag ended
                delegate?.sliderValueChange(sliderTag: sliderTag, sliderValue: Int(slider.value), endEditing: true)
                break
            default:
                break
            }
        }
    }
}
