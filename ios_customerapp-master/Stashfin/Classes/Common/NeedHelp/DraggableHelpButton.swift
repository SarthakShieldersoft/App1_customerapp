//
//  DraggableHelpButton.swift
//  Stashfin
//
//  Created by Mac New on 25/12/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import Foundation

class DraggableHelpButton: UIView {
    
    @IBOutlet var customContainerVw: UIView!
    @IBOutlet weak var button: UIButton!
      
    private var pageName: NeedHelpPage!

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("DraggableHelpButton", owner: self, options: nil)
        customContainerVw.fixInView(self)
        self.layer.masksToBounds = true
        
        self.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handler)))
    }
    
    @objc func handler(gesture: UIPanGestureRecognizer){
        if let topVC = CommonHandler.shared().currentNavController.topViewController {
            
            let location = gesture.location(in: topVC.view)
            if let draggedView = gesture.view {
                
                if location.y < CommonUtils.shared().getTopPadding() + Constants.HEADER_HEIGHT + draggedView.frame.size.height {
                    draggedView.center = CGPoint(x: location.x, y: CommonUtils.shared().getTopPadding() + Constants.HEADER_HEIGHT + draggedView.frame.size.height)
                }
                else if location.y > topVC.view.layer.frame.size.height - CommonUtils.shared().getBottomPadding() {
                    draggedView.center = CGPoint(x: location.x, y: topVC.view.layer.frame.size.height - CommonUtils.shared().getBottomPadding() - draggedView.frame.size.height / 2)
                }
                else {
                    draggedView.center = location
                }
                
                if gesture.state == .ended {
                    if self.frame.midX >= topVC.view.layer.frame.width / 2 {
                        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseIn, animations: {
                            self.center.x = topVC.view.layer.frame.width - 40
                        }, completion: nil)
                    }
                    else{
                        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseIn, animations: {
                            self.center.x = 40
                        }, completion: nil)
                    }
                }
            }
        }
    }
    
    func setProperties(pageName: NeedHelpPage) {
        self.pageName = pageName
        
        self.button.setButtonShadow()
        self.button.layer.cornerRadius = self.button.frame.size.width/2
    }
    
    @IBAction func buttonAction(_ sender: UIButton) {
        CommonHandler.shared().needHelpButtonAction(pageName: self.pageName)
    }
}
