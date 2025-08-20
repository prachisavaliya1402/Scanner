//
//  DisplayDocTableCell.swift
//  AllScanner
//
//  Created by Apple on 23/07/23.
//

import UIKit

class DisplayDocTableCell: UITableViewCell {
    
    @IBOutlet weak var vwouter: UIView!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblDate: UILabel!
    @IBOutlet weak var btnShare: UIButton!
    @IBOutlet weak var btnMore: UIButton!
    @IBOutlet weak var imgPDF: UIImageView!
    @IBOutlet weak var lblpage: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        vwouter.layer.cornerRadius = 10.0
        vwouter.layer.borderWidth = 1.0
        imgPDF.layer.cornerRadius = 10.0
        imgPDF.clipsToBounds = true
        vwouter.layer.borderColor = CGColor(red: 232.0/255.0, green: 232.0/255.0, blue: 232.0/255.0, alpha: 1.0)
        lblpage.layer.cornerRadius = lblpage.frame.size.height / 2
        lblpage.clipsToBounds = true
}

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
