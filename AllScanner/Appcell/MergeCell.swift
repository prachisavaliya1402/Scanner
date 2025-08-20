//
//  MergeCell.swift
//  AllScanner
//
//  Created by prachi on 22/03/24.
//

import UIKit

class MergeCell: UITableViewCell {
    
    
    @IBOutlet weak var vwOuter: UIView!
    @IBOutlet weak var icnremove: UIButton!
    @IBOutlet weak var imgFiles: UIImageView!
    @IBOutlet weak var lblFileName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        
        
        
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        vwOuter.layer.cornerRadius = 10.0
        vwOuter.clipsToBounds = true
        
        
        

        // Configure the view for the selected state
    }
    
}
