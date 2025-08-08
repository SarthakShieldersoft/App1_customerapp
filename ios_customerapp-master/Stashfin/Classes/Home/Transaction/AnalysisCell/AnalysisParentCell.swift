//
//  AnalysisParentCell.swift
//  Stashfin
//
//  Created by Mac on 27/09/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol AnalysisParentCellDelegate {
    func reloadCell()
}

class AnalysisParentCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var countLabel: UILabel!

    @IBOutlet weak var catImageView: UIImageView!
    @IBOutlet weak var arrowButton: UIButton!
    @IBOutlet weak var colorView: UIView!

    @IBOutlet weak var tableView: UITableView!
    
    private var listModelArray: [SpendingModel] = []
    private var tempListModelArray: [SpendingModel] = []

    private var delegate: AnalysisParentCellDelegate?
    private var childLineColor: UIColor!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        tableView.register(UINib(nibName: "AnalysisChildCell", bundle: nil), forCellReuseIdentifier: "AnalysisChildCell")
    }
    
    func setProperties(title: String, count: Int, arrList: [SpendingModel], delegate: AnalysisParentCellDelegate? = nil, catImageName: String, parentLineColor: UIColor, childLineColor: UIColor, isFirstCell: Bool, isLastCell: Bool) {
        
        self.backgroundColor = .white
        self.selectionStyle = .none
        self.accessoryType = .none

        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(21)
        titleLabel.text = title
        
        countLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        countLabel.textColor = .gray
        countLabel.text = "Count: \(count)"
        
        self.childLineColor = childLineColor
        colorView.backgroundColor = parentLineColor
        
        if isFirstCell {
            colorView.round(corners: [.topLeft, .topRight], cornerRadius: 6)
        }
        else if isLastCell {
            colorView.round(corners: [.bottomLeft, .bottomRight], cornerRadius: 6)
        }
        
        catImageView.image = UIImage(named: catImageName)
        
        self.listModelArray = arrList
        self.delegate = delegate
        
        self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(collapseExpandCell)))
    }
    
    @IBAction func arrowButtonAction(_ sender: UIButton) {
        collapseExpandCell()
    }
    
    @objc func collapseExpandCell() {
        
        if !self.listModelArray.isEmpty {
            arrowButton.isSelected = !arrowButton.isSelected
            
            if arrowButton.isSelected {
                self.tempListModelArray = self.listModelArray
            }
            else {
                self.tempListModelArray.removeAll()
            }
            tableView.reloadData()
            delegate?.reloadCell()
        }
    }
}

extension AnalysisParentCell: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tempListModelArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let model = tempListModelArray[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "AnalysisChildCell", for: indexPath) as! AnalysisChildCell
        cell.setProperties(category: model.category, txn_counts: model.txn_counts, amount: model.amount, lineColor: self.childLineColor)
        return cell
    }
}
