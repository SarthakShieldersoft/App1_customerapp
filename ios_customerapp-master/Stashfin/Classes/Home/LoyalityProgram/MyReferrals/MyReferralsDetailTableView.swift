
import UIKit

class MyReferralsDetailTableViewCell: UITableViewCell {
    
    @IBOutlet fileprivate weak var subTitleLbl: UILabel!
    @IBOutlet fileprivate weak var imgView: UIImageView!

    @IBOutlet weak var seperatorDown: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    
    func setData(item : KeyValueCellModel){
        imgView.image = UIImage(named: item.imageName ?? "")
        seperatorDown.backgroundColor = Color.LIGHT_GRAY
        subTitleLbl.attributedText = item.attributedString
    }
}
