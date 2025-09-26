//
//  recordField1042S.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation


class recordField1042S
{
    var ssColName: String
    var name: String
    var startPos: Int
    var endPos: Int
    var length: Int
    var value: String
    var validationRule: String
    var validationRequirements: String
    var required: Bool
    var fieldIndex: Int
    var paddedValue: Bool
    var spreadsheetColumn: String
    
    
    init(ssName: String = "", fromName name: String, fromStart start: Int, fromEnd end: Int, fromLength len:Int, fromValue value: String = "", fromValidation validRule: String = "", fromValidationReq validReq: String = "", fromRequired required: Bool = true, fromPaddedValue paddedValue: Bool = false, fromSpreadsheetColumn spreadsheetColumn: String = "")
    {
        self.ssColName = ssName
        self.name = name
        self.startPos = start
        self.endPos = end
        self.length = len
        self.value = value
        self.validationRule = validRule
        self.validationRequirements = validReq
        self.required = required
        self.fieldIndex = 0
        self.paddedValue = paddedValue
        self.spreadsheetColumn = spreadsheetColumn
    }
}
