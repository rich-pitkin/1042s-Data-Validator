//
//  FRecord.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation

class FRecord : record1042S
{
    
    init(line: Int)
    {
        super.init(line: line, name: "F Record", type: form1042SConstants.RecordType.F)
        
        self.fieldList.append( recordField1042S(fromName: "recordType", fromStart: 1, fromEnd: 1, fromLength: 1, fromValidation: "^F$", fromValidationReq: "Must be F", fromSpreadsheetColumn: "A") )
        self.fieldList.append( recordField1042S(fromName: "withholdingAgentCount", fromStart: 2, fromEnd: 4, fromLength: 3, fromValidation: "^(?=[0-9]{3}$)0*[1-9][0-9]*", fromValidationReq: "must be 3 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "B"))
        self.fieldList.append( recordField1042S(fromName: "reserved1", fromStart: 5, fromEnd: 1010, fromLength: 1006, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "C")) // must be blank
        self.fieldList.append( recordField1042S(fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^(?=[0-9]{8}$)0*[1-9][0-9]*", fromValidationReq: "must be 8 digit zero padded integer (and not zero)", fromSpreadsheetColumn: "D")) // numeric, must be right justified with zeroes e.g. 00000001 (Regex uses a lookahead to match exat string length - https://oreil.ly/2Mzq431)
        //        self.fieldList.append( recordField1042S(fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^{8}$", fromValidationReq: "must be 8 digit zero padded integer
        self.fieldList.append( recordField1042S(fromName: "CRLF", fromStart: 1019, fromEnd: 1020, fromLength: 2, fromRequired: false, fromSpreadsheetColumn: "E")) // blanks or CR/LF characters
        self.setFieldIndexes()
        
    }
    
    
    override func fieldValidation() -> Bool
    {
        let valid = super.fieldValidation()
        
        // no specific field validation for the F Record
        
        return valid
    }
    
}
