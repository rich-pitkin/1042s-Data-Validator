//
//  errorItem.swift
//  1042S Sanity Checker
//
//  Created by Richard Pitkin on 17/01/2022.
//  Copyright © 2022 Richard Pitkin. All rights reserved.
//

import Foundation

class errorItem
{
    var recordType: form1042SConstants.RecordType
    var spreadsheetLine: Int
    var spreadsheetColumn: String
    var accountNumber: String
    var errorText: String
    var originalText: String
    
    init(fromRecordType recordType: form1042SConstants.RecordType, fromSpreadsheetLine ssLine: Int, fromSpreadsheetColumn ssCol: String, fromAccountNumber acNum: String = "", fromErrorText errorText: String, fromOriginalText oText: String)
    {
        self.recordType = recordType
        self.spreadsheetLine = ssLine
        self.spreadsheetColumn = ssCol
        self.accountNumber = acNum
        self.errorText = errorText
        self.originalText = oText
    }
}
