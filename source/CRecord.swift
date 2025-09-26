//
//  CRecord.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation

class CRecord : record1042S
{
    
    init(line: Int)
    {
        super.init(line: line, name: "C Record", type: form1042SConstants.RecordType.C)
        
        self.fieldList.append( recordField1042S(fromName: "recordType", fromStart: 1, fromEnd: 1, fromLength: 1, fromValidation: "^C$", fromValidationReq: "Must be C", fromSpreadsheetColumn: "A") )
        self.fieldList.append( recordField1042S(fromName: "totalQRecords", fromStart: 2, fromEnd: 9, fromLength: 8, fromValidation: "^(?=[0-9]{8}$)0*[1-9][0-9]*", fromValidationReq: "must be 8 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "B"))
        self.fieldList.append( recordField1042S(fromName: "blank", fromStart: 10, fromEnd: 15, fromLength: 6, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "C")) // must be blank
        self.fieldList.append( recordField1042S(fromName: "totalGrossAmountPaid", fromStart: 16, fromEnd: 30, fromLength: 15, fromValidation: "^(?=[0-9]{15}$)0*[1-9][0-9]*", fromValidationReq: "must be zero padded 15 digit number", fromSpreadsheetColumn: "D") )
        self.fieldList.append( recordField1042S(fromName: "totalWithholdingCredit", fromStart: 31, fromEnd: 45, fromLength: 15, fromValidation: "^(?=[0-9]{15}$)0*[0-9]*", fromValidationReq: "must be zero padded 15 digit number", fromSpreadsheetColumn: "E") )
        self.fieldList.append( recordField1042S(fromName: "reserved1", fromStart: 46, fromEnd: 1010, fromLength: 965, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "F")) // must be blank
        self.fieldList.append( recordField1042S(fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^(?=[0-9]{8}$)0*[1-9][0-9]*", fromValidationReq: "must be 8 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "G")) // numeric, must be right justified with zeroes e.g. 00000001 (Regex uses a lookahead to match exat string length - https://oreil.ly/2Mzq431)
        //        self.fieldList.append( recordField1042S(fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^{8}$", fromValidationReq: "must be 8 digit zero padded integer
        self.fieldList.append( recordField1042S(fromName: "CRLF", fromStart: 1019, fromEnd: 1020, fromLength: 2, fromRequired: false, fromSpreadsheetColumn: "H")) // blanks or CR/LF characters
        self.setFieldIndexes()
        
    }
    
    
    override func fieldValidation() -> Bool
    {
        let valid = super.fieldValidation()
        
        // no specific field validation for the C Record
        
        return valid
    }
    
}
