//
//  FontFamilyCell.swift
//  AllScanner
//
//  Created by prachi on 27/04/24.
//

import UIKit

class FontFamilyCell: UITableViewCell {

    @IBOutlet weak var lblFontName: UILabel!
    @IBOutlet weak var btnSelectFont: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
