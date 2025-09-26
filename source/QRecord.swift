//
//  QRecord.swift
//  1042S Checker
//
//  Created by Richard Pitkin on 31/01/2019.
//  Copyright © 2019 TConsult Ltd. All rights reserved.
//

import Foundation

class QRecord : record1042S
{
   
    init(line: Int)
    {
        super.init(line: line, name: "Q Record", type: form1042SConstants.RecordType.Q)
        
        let validCharsRule =  "^%*[A-Za-z0-9&\\-,'/#. ]*$"
        let validCharsMsg = "valid chars A-Z, 0-9, &, -, comma, space, ', /, #, . percent is valid only for first char"
        let statusCodeRule = "^(?=[0-9]{2}$)0*[1-9][0-9]*"
        let statusCodeMsg = "must be 2 digit zero padded integer (and not zero)"
        
        self.fieldList.append( recordField1042S(ssName: "Record Type", fromName: "recordType", fromStart: 1, fromEnd: 1, fromLength: 1, fromValidation: "^Q$", fromValidationReq: "Must be Q", fromSpreadsheetColumn: "A") )
        self.fieldList.append( recordField1042S(ssName: "Amended Return Indcator", fromName: "returnTypeInd", fromStart: 2, fromEnd: 2, fromLength: 1, fromValidation: "^1|0$", fromValidationReq: "Must be 0 (Original) or 1 (Amended)", fromSpreadsheetColumn: "B") )
        self.fieldList.append( recordField1042S(ssName: "Pro-rata basis reporting", fromName: "proRataBasisReporting", fromStart: 3, fromEnd: 3, fromLength: 1, fromValidation: "^1|0$", fromValidationReq: "Must be 0 (Not Pro Rata) or 1 (Pro Rata Basis Reporting)", fromSpreadsheetColumn: "C") )
        self.fieldList.append( recordField1042S(ssName: "Income Code", fromName: "incomeCode", fromStart: 4, fromEnd: 5, fromLength: 2, fromValidation: "^0[1-9]$|^[1-6][0-9]$", fromValidationReq: "must be zero padded 2 digit number - not 00", fromPaddedValue: true, fromSpreadsheetColumn: "D") )
        self.fieldList.append( recordField1042S(ssName: "Gross Income", fromName: "grossIncome", fromStart: 6, fromEnd: 17, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "E") )
        self.fieldList.append( recordField1042S(ssName: "Withholding Allowance", fromName: "withholdingAllowance", fromStart: 18, fromEnd: 29, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromRequired: false, fromPaddedValue: true, fromSpreadsheetColumn: "F") )
        self.fieldList.append( recordField1042S(ssName: "Net Income", fromName: "netIncome", fromStart: 30, fromEnd: 41, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "G") )
        self.fieldList.append( recordField1042S(ssName: "Chapter 3 Tax Rate", fromName: "chap3TaxRate", fromStart: 42, fromEnd: 45, fromLength: 4, fromValidation: "^(?=[0-9]{4}$)[0-9]*", fromValidationReq: "must be zero padded 4 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "H") )
        self.fieldList.append( recordField1042S(ssName: "Chapter 3 Exemption Code", fromName: "chap3ExemptCode", fromStart: 46, fromEnd: 47, fromLength: 2, fromValidation: "^[0-2][0-9]$", fromValidationReq: "must be zero padded 2 digit number - not 00", fromPaddedValue: true, fromSpreadsheetColumn: "I") )
        self.fieldList.append( recordField1042S(ssName: "Recipient Country for Tax Purposes", fromName: "recipCountryOfResidence", fromStart: 48, fromEnd: 49, fromLength: 2, fromValidation: "^[A-Z][A-Z]$|^$", fromValidationReq: "must be 2 character upper case Alphabetic only", fromSpreadsheetColumn: "J")) // must not be US, can be blank if paying "unknown recipient"
        self.fieldList.append( recordField1042S(ssName: "Chapter 4 Tax Rate", fromName: "chap4TaxRate", fromStart: 50, fromEnd: 53, fromLength: 4, fromValidation: "^0000$|^3000$", fromValidationReq: "can only be either 0000 or 3000", fromSpreadsheetColumn: "K"))
        self.fieldList.append( recordField1042S(ssName: "Chapter 4 Exemption Code", fromName: "chap4ExemptCode", fromStart: 54, fromEnd: 55, fromLength: 2, fromValidation: "^[1-2][0-9]$|^00$", fromValidationReq: "must be 2 digit number between 13 and 21 or 00", fromSpreadsheetColumn: "L") )
        self.fieldList.append( recordField1042S(ssName: "Limitiations of Benefit Code", fromName: "LOBCode", fromStart: 56, fromEnd: 57, fromLength: 2, fromValidation: "^[0-1][0-9]$|^$", fromValidationReq: "must be 2 digit number between 02 and 11 or blank", fromRequired: false, fromSpreadsheetColumn: "M") )
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved1", fromStart: 58, fromEnd: 59, fromLength: 2, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "N")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "Amount Repaid", fromName: "amountRepaid", fromStart: 60, fromEnd: 71, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromRequired: false, fromPaddedValue: true, fromSpreadsheetColumn: "O") )
        self.fieldList.append( recordField1042S(ssName: "Account Number", fromName: "recipACNum", fromStart: 72, fromEnd: 91, fromLength: 20, fromValidation: "^[0-9- A-Za-z]*$|^$", fromValidationReq: "can contain only alpha, number, hyphen and blanks or be entirely blank", fromRequired: false, fromSpreadsheetColumn: "P"))
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved2", fromStart: 92, fromEnd: 93, fromLength: 2, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "Q")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "Recipient Name Line 1", fromName: "recipNameLine1", fromStart: 94, fromEnd: 133, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromSpreadsheetColumn: "R"))
        self.fieldList.append( recordField1042S(ssName: "Recipient Name Line 2", fromName: "recipNameLine2", fromStart: 134, fromEnd: 173, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "S"))
        self.fieldList.append( recordField1042S(ssName: "Recipient Name Line 3", fromName: "recipNameLine3", fromStart: 174, fromEnd: 213, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "T"))
        self.fieldList.append( recordField1042S(ssName: "Recipient Street Address Line 1", fromName: "recipStreetLine1", fromStart: 214, fromEnd: 253, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromSpreadsheetColumn: "U"))
        self.fieldList.append( recordField1042S(ssName: "Recipient Street Address Line 2", fromName: "recipStreetLine2", fromStart: 254, fromEnd: 293, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:"valid chars A-Z, 0-9, &, -, comma, space, ', /, #, . ", fromRequired: false, fromSpreadsheetColumn: "V"))
        self.fieldList.append( recordField1042S(ssName: "Recipient City", fromName: "recipCity", fromStart: 294, fromEnd: 333, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromSpreadsheetColumn: "W"))
        self.fieldList.append( recordField1042S(ssName: "Recipient State", fromName: "recipStateCode", fromStart: 334, fromEnd: 335, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "X")) // only requred if a US transmitter - i.e. if country code is blank (or US probably)
        self.fieldList.append( recordField1042S(ssName: "Recipient Province", fromName: "recipProvinceCode", fromStart: 336, fromEnd: 337, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "Y")) // only required if CA country codex
        self.fieldList.append( recordField1042S(ssName: "Recipient Country", fromName: "recipCountryCode", fromStart: 338, fromEnd: 339, fromLength: 2, fromValidation: "^[A-Z]*$|^$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "Z")) // only required if foriegn address - must not be U.S.
        self.fieldList.append( recordField1042S(ssName: "Recipient Postal Code", fromName: "recipZipCode", fromStart: 340, fromEnd: 348, fromLength: 9, fromValidation: "^[A-Z0-9 ]*$", fromValidationReq: "Alphanumeric only", fromSpreadsheetColumn: "AA")) // if US, then numeric chars, else alpha numeric
        self.fieldList.append( recordField1042S(ssName: "Recipient US TIN", fromName: "recipUSTIN", fromStart: 349, fromEnd: 357, fromLength: 9, fromValidation: "^(?=[0-9]{9}$)[0-9]*|^$", fromValidationReq: "must be 9 digit numeric only, no blanks hyphens or alphas or TINS consisting of the same digits", fromRequired: false, fromSpreadsheetColumn: "AB"))
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved3", fromStart: 358, fromEnd: 358, fromLength: 1, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "AC")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "US Federal Tax Withheld", fromName: "USFedTaxWithheld", fromStart: 359, fromEnd: 370, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "AD") )
        self.fieldList.append( recordField1042S(ssName: "Withholding by Other Agents", fromName: "withholdingOtherAgents", fromStart: 371, fromEnd: 382, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "AE") )
        self.fieldList.append( recordField1042S(ssName: "Total Withholding Credit", fromName: "totalWithholdingCredit", fromStart: 383, fromEnd: 394, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "AF") )
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved4", fromStart: 395, fromEnd: 400, fromLength: 6, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "AG")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "Intermediary Name Line 1", fromName: "NQINameLine1", fromStart: 401, fromEnd: 440, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AH"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary Name Line 2", fromName: "NQINameLine2", fromStart: 441, fromEnd: 480, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AI"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary Name Line 3", fromName: "NQINameLine3", fromStart: 481, fromEnd: 520, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AJ"))
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved5", fromStart: 521, fromEnd: 522, fromLength: 2, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "AK")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "Intermediary Street Address Line 1", fromName: "NQIStreetLine1", fromStart: 523, fromEnd: 562, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AL"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary Street Address Line 2", fromName: "NQIStreetLine2", fromStart: 563, fromEnd: 602, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:"valid chars A-Z, 0-9, &, -, comma, space, ', /, #, . ", fromRequired: false, fromSpreadsheetColumn: "AM"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary City", fromName: "NQICity", fromStart: 603, fromEnd: 642, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AN"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary State", fromName: "NQIStateCode", fromStart: 643, fromEnd: 644, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "AO")) // only requred if a US transmitter - i.e. if country code is blank (or US probably)
        self.fieldList.append( recordField1042S(ssName: "Intermediary Province", fromName: "NQIProvinceCode", fromStart: 645, fromEnd: 646, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "AP")) // only required if CA country codex
        self.fieldList.append( recordField1042S(ssName: "Intermediary Country", fromName: "NQICountryCode", fromStart: 647, fromEnd: 648, fromLength: 2, fromValidation: "^[A-Z]*$|^$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "AQ")) // only required if foriegn address - must not be U.S.
        self.fieldList.append( recordField1042S(ssName: "Intermediary Postal Code", fromName: "NQIZipCode", fromStart: 649, fromEnd: 657, fromLength: 9, fromValidation: "^[A-Z0-9 ]*$", fromValidationReq: "Alphanumeric only", fromRequired: false, fromSpreadsheetColumn: "AR")) // if US, then numeric chars, else alpha numeric
        self.fieldList.append( recordField1042S(ssName: "Intermediary US Taxpayer Identification Number", fromName: "NQIUSTIN", fromStart: 658, fromEnd: 666, fromLength: 9, fromValidation: "^(?=[0-9]{9}$)[0-9]*|^$", fromValidationReq: "must be 9 digit numeric only, no blanks hyphens or alphas or TINS consisting of the same digits", fromRequired: false, fromSpreadsheetColumn: "AS"))
        self.fieldList.append( recordField1042S(ssName: "PayerName", fromName: "payersName", fromStart: 667, fromEnd: 706, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AT"))
        self.fieldList.append( recordField1042S(ssName: "Payer US Tax Identification Number", fromName: "payersUSTIN", fromStart: 707, fromEnd: 715, fromLength: 9, fromValidation: "^(?=[0-9]{9}$)[0-9]*|^$", fromValidationReq: "must be 9 digit numeric only, no blanks hyphens or alphas or TINS consisting of the same digits", fromRequired: false, fromSpreadsheetColumn: "AU"))
        self.fieldList.append( recordField1042S(ssName: "State Income Tax Withheld", fromName: "stateIncomeTaxWithheld", fromStart: 716, fromEnd: 727, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "AV") )
        self.fieldList.append( recordField1042S(ssName: "Payer State Tax Numner", fromName: "payersStateTaxNumber", fromStart: 728, fromEnd: 737, fromLength: 10, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AW"))
        self.fieldList.append( recordField1042S(ssName: "Payer State Code", fromName: "payersStateCode", fromStart: 738, fromEnd: 739, fromLength: 2, fromValidation: "^[A-Z]*$", fromValidationReq: "upper case Alphabetic only", fromRequired: false, fromSpreadsheetColumn: "AX")) // state/province/APO-FPO codes
        self.fieldList.append( recordField1042S(ssName: "Special Data Entries", fromName: "specialDataEntries", fromStart: 740, fromEnd: 760, fromLength: 21, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "AY"))
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved6", fromStart: 761, fromEnd: 761, fromLength: 1, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "AZ")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "Recipient Foreign Tax ID", fromName: "recipForeignTIN", fromStart: 762, fromEnd: 783, fromLength: 22, fromValidation: validCharsRule, fromValidationReq: validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "BA"))
        self.fieldList.append( recordField1042S(ssName: "Chapter Indicator", fromName: "chapInd", fromStart: 784, fromEnd: 784, fromLength: 1, fromValidation: "3|4", fromValidationReq: "must be either 3 or 4", fromRequired: false, fromSpreadsheetColumn: "BB"))
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved7", fromStart: 785, fromEnd: 785, fromLength: 1, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "BC")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "Recipient Chapter 3 Status Code", fromName: "recipChap3StatusCode", fromStart: 786, fromEnd: 787, fromLength: 2, fromValidation: statusCodeRule, fromValidationReq: statusCodeMsg, fromRequired: false, fromSpreadsheetColumn: "BD"))
        self.fieldList.append( recordField1042S(ssName: "Recipient Chapter 4 Status Code", fromName: "recipChap4StatusCode", fromStart: 788, fromEnd: 789, fromLength: 2, fromValidation: statusCodeRule, fromValidationReq: statusCodeMsg, fromRequired: false, fromSpreadsheetColumn: "BE"))
        self.fieldList.append( recordField1042S(ssName: "Tax Not Deposited Under Escrow", fromName: "escrowProcInd", fromStart: 790, fromEnd: 790, fromLength: 1, fromValidation: "1|^$", fromValidationReq: "must be either 1 or blank", fromRequired: false, fromSpreadsheetColumn: "BF"))
        self.fieldList.append( recordField1042S(ssName: "Recipient GIIN", fromName: "recipGIIN", fromStart: 791, fromEnd: 809, fromLength: 19, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "BG"))
        self.fieldList.append( recordField1042S(ssName: "Amended Return Indcator", fromName: "amendReturnInd", fromStart: 810, fromEnd: 810, fromLength: 1, fromValidation: "G|C|^$", fromValidationReq: "must be G (one step or first of a two step amended return, C (second part of a two step return), or blank", fromRequired: false, fromSpreadsheetColumn: "BH"))
        self.fieldList.append( recordField1042S(ssName: "Recipient Date of Birth", fromName: "recipDOB", fromStart: 811, fromEnd: 818, fromLength: 8, fromValidation: "^(19|20)\\d\\d((0[1-9])|(1[0-2]))(0[1-9]|[12][0-9]|3[01])$|^$", fromValidationReq: "must be date format YYYYMMDD", fromRequired: false, fromSpreadsheetColumn: "BI"))
        self.fieldList.append( recordField1042S(ssName: "Tax Paid by Withholding Agent", fromName: "taxPaidByWA", fromStart: 819, fromEnd: 830, fromLength: 12, fromValidation: "^(?=[0-9]{12}$)[0-9]*", fromValidationReq: "must be zero padded 12 digit number", fromRequired: false, fromPaddedValue: true, fromSpreadsheetColumn: "BJ") )
        self.fieldList.append( recordField1042S(ssName: "Intermediary or Flow Through Entity GIIN", fromName: "IMYFTEGIIN", fromStart: 831, fromEnd: 849, fromLength: 19, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "BK"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary Chapter 3 Status Code", fromName: "IMYFTEChap3StatusCode", fromStart: 850, fromEnd: 851, fromLength: 2, fromValidation: statusCodeRule+"|^$", fromValidationReq: statusCodeMsg, fromRequired: false, fromSpreadsheetColumn: "BL"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary Chapter 4 Status Code", fromName: "IMYFTEChap4StatusCode", fromStart: 852, fromEnd: 853, fromLength: 2, fromValidation: statusCodeRule+"|^$", fromValidationReq: statusCodeMsg, fromRequired: false, fromSpreadsheetColumn: "BM"))
        self.fieldList.append( recordField1042S(ssName: "Intermediary Foreign Tax ID", fromName: "IMYFTEForeignTIN", fromStart: 854, fromEnd: 875, fromLength: 22, fromValidation: validCharsRule, fromValidationReq: validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "BN"))
        self.fieldList.append( recordField1042S(ssName: "Payer GIIN", fromName: "payersGIIN", fromStart: 876, fromEnd: 894, fromLength: 19, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "BO"))
        self.fieldList.append( recordField1042S(ssName: "Primary Withholding Agent Name Line 1", fromName: "PWANameLine1", fromStart: 895, fromEnd: 934, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromSpreadsheetColumn: "BP"))
        self.fieldList.append( recordField1042S(ssName: "Primary Withholding Agent Name Line 2", fromName: "PWANameLine2", fromStart: 935, fromEnd: 974, fromLength: 40, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromRequired: false, fromSpreadsheetColumn: "BQ"))
        self.fieldList.append( recordField1042S(ssName: "Primary Withholding Agent EIN", fromName: "PWAEIN", fromStart: 975, fromEnd: 983, fromLength: 9, fromValidation: validCharsRule, fromValidationReq:validCharsMsg, fromSpreadsheetColumn: "BR"))
        self.fieldList.append( recordField1042S(ssName: "Payer Chapter 3 Status Code", fromName: "payersChap3StatusCode", fromStart: 984, fromEnd: 985, fromLength: 2, fromValidation: statusCodeRule+"|^$", fromValidationReq: statusCodeMsg, fromRequired: false, fromSpreadsheetColumn: "BS")) // can be blank
        self.fieldList.append( recordField1042S(ssName: "Payer Chapter 4 Status Code", fromName: "payersChap4StatusCode", fromStart: 986, fromEnd: 987, fromLength: 2, fromValidation: statusCodeRule+"|^$", fromValidationReq: statusCodeMsg, fromRequired: false, fromSpreadsheetColumn: "BT"))
        // from the 1042-S instructions: Unique form identifier. Withholding agents must assign a unique identifying number to each Form 1042-S they file. This identifying number is used, for example, to identify which information return is being corrected or amended when multiple information returns are filed by a withholding agent with respect to the same recipient. The unique identifying number cannot be the recipient's U.S. or foreign TIN. The unique identifying number must be numeric. The length of a given identifying number must be exactly 10 digits. The identifying number must be unique to each original Form 1042-S filed for the current year. The identifying number can be used on a new
        self.fieldList.append( recordField1042S(ssName: "Unique Form ID", fromName: "uniqueFormIdentifier", fromStart: 988, fromEnd: 997, fromLength: 10, fromValidation: "^(?=[0-9]{10}$)[0-9]*$", fromValidationReq: "must be zero padded 10 digit number", fromPaddedValue: true, fromSpreadsheetColumn: "BU"))
        self.fieldList.append( recordField1042S(ssName: "Amendment Number", fromName: "amendmentNumber", fromStart: 998, fromEnd: 998, fromLength: 1, fromValidation: "[1-9]|^$", fromValidationReq: "must be a single digt number (not zero) or blank", fromRequired: false, fromSpreadsheetColumn: "BV"))
        self.fieldList.append( recordField1042S(ssName: "Withholding occurred in a previous year", fromName: "withholdingSubsequentYear", fromStart: 999, fromEnd: 999, fromLength: 1, fromValidation: "1|^$", fromValidationReq: "must be 1 or blank", fromRequired: false, fromSpreadsheetColumn: "BW"))
        self.fieldList.append( recordField1042S(ssName: "RESERVED", fromName: "reserved8", fromStart: 1000, fromEnd: 1010, fromLength: 11, fromValidation: "^$", fromValidationReq: "must be blank", fromRequired: false, fromSpreadsheetColumn: "BX")) // must be blank
        self.fieldList.append( recordField1042S(ssName: "Sequence Number", fromName: "recSeqNum", fromStart: 1011, fromEnd: 1018, fromLength: 8, fromValidation: "^(?=[0-9]{8}$)0*[1-9][0-9]*", fromValidationReq: "must be 8 digit zero padded integer (and not zero)", fromPaddedValue: true, fromSpreadsheetColumn: "BY"))
        self.fieldList.append( recordField1042S(ssName: "End of Line", fromName: "CRLF", fromStart: 1019, fromEnd: 1020, fromLength: 2, fromRequired: false, fromSpreadsheetColumn: "BZ")) // blanks or CR/LF characters
        
        self.setFieldIndexes()
    }
    
    override func loadRec(fields: [String], suppressPadding: Bool) -> record1042S {
        // look in the list of fields for the account number and set
        for currField in self.fieldList
        {
            if currField.name == "recipACNum"
            {
                self.accountNumber = fields[currField.fieldIndex];
            }
        }
        
        // now perform the superclass loadRec
        return super.loadRec(fields: fields, suppressPadding: suppressPadding)
    }
    
    override func fieldValidation() -> Bool
    {
        // field format vlaidation
        var valid =  super.fieldValidation()
        
        
        // Q record specific cross field validation
        let grossIncome = self.findField(byName: "grossIncome")
        let incomeCode = self.findField(byName: "incomeCode")
        let withholdingAllowance = self.findField(byName: "withholdingAllowance")
        let C3TaxRate = self.findField(byName: "chap3TaxRate")
        let C3ExemptCode = self.findField(byName: "chap3ExemptCode")
        let recipientCountryOfResidence = self.findField(byName: "recipCountryOfResidence")
        let C4TaxRate = self.findField(byName: "chap4TaxRate")
        let C4ExemptCode = self.findField(byName: "chap4ExemptCode")
        let LOBCode = self.findField(byName: "LOBCode")
        let recipChap3StatusCode = self.findField(byName: "recipChap3StatusCode")
        let recipChap4StatusCode = self.findField(byName: "recipChap4StatusCode")
        let recipientNameLine1 = self.findField(byName: "recipNameLine1")
        let recipientNameLine2 = self.findField(byName: "recipNameLine2")
        let recipientNameLine3 = self.findField(byName: "recipNameLine3")
        let recipientStreetLine1 = self.findField(byName: "recipStreetLine1")
        let recipientStreetLine2 = self.findField(byName: "recipStreetLine2")
        //        let recipientStateCode = self.findField(byName: "recipStateCode")
        //        let recipientProvinceCode = self.findField(byName: "recipProvinceCode")
        //        let recipientCountryCode = self.findField(byName: "recipCountryCode")
        let totalWithholdingCredit = self.findField(byName: "totalWithholdingCredit")
        let USFedTaxWithheld = self.findField(byName: "USFedTaxWithheld")
        let withholdingByOtherAgents = self.findField(byName: "withholdingOtherAgents")
        let amountRepaid = self.findField(byName: "amountRepaid")
        let payersName = self.findField(byName: "payersName")
        let payersUSTIN = self.findField(byName: "payersUSTIN")
        let payersStateCode = self.findField(byName: "payersStateCode")
//        let uniqueFormIdentifier = self.findField(byName: "uniqueFormIdentifier")
        let RTInd = self.findField(byName: "returnTypeInd")
        let amendmentNumber = self.findField(byName: "amendmentNumber")
        
        // Gross Income: Only amended returns an report zero amounts
        if (grossIncome != nil && Int(grossIncome!.value) == 0)
        {
            if (RTInd != nil && Int(RTInd!.value) != 1)
            {
                self.addErrorMessage(message: "Gross Income can only be zero for Amended returns", theField: grossIncome)
                valid = false
            }
        }
        // Withholding allowance: used with income codes 16-20 and 42 only
        if (withholdingAllowance != nil && incomeCode != nil)
        {
            let wAllowance = Int(withholdingAllowance!.value)
            let iCode = Int(incomeCode!.value)
            
            if iCode != nil
            {
                if wAllowance != nil &&  wAllowance! != 0
                {
                    if [16,17,18,19,20,42].contains(iCode!) == false
                    {
                        self.addErrorMessage(message: "Withholding allowance is only valid with income types 16,17,18,19,20 or 42", theField: withholdingAllowance)
                        valid = false
                    }
                }
                else
                {
                    // check the income code against the list of valid income codes
                    if form1042SConstants.incomeCodes.contains(incomeCode!.value) == false
                    {
                        self.addErrorMessage(message: "supplied income code \(incomeCode!.value) is not in the list of valid values", theField: incomeCode)
                        valid = false
                    }

                }
            }
        }
        
        
        if (C3ExemptCode != nil && C3TaxRate != nil)
        {
            // Chapter 3 tax rate: must not be blank if reporting under chapter 3 - check against chap 3 exempt code - check against valid tax rate list
            if form1042SConstants.validChap3TaxRates.contains(C3TaxRate!.value) == false
            {
                self.addErrorMessage(message: "supplied Chapter 3 tax rate is not in the list of valid values", theField: C3TaxRate)
                valid = false
            }
            
            let exCode = C3ExemptCode!.value
            let taxRate = Int(C3TaxRate!.value)
            
            // Chapter 3 exemption code: if chap 3 tax rate = 0, then match against chap 3 exempt code list. If Chap 3 tax rate > 0 and not due to backup withholding, then must be 00.
            if taxRate != nil && taxRate! == 0
            {
                if  exCode == ""
                {
                    self.addErrorMessage(message: "Chapter 3 exemption code must be provided if Chapter 3 Tax Rate is zero", theField: C3ExemptCode)
                    valid = false
                }
                else
                {
                    let validExCode = form1042SConstants.chap3ExemptionCodes.contains(exCode) || exCode == "00"
                    
                    if (!validExCode)
                    {
                        self.addErrorMessage(message: "Chapter 3 exemption code is not in the list of valid chapter 3 exemption codes", theField: C3ExemptCode)
                        valid = false
                    }
                    else
                    {
                        if C3TaxRate!.value == ""
                        {
                            self.addErrorMessage(message: "Chapter 3 exemption code must be specified if tax rate is zero", theField: C3ExemptCode)
                            valid = false
                        }
                    }
                    // if code 12, then chap 4 must be non-zero
                    
                }
            }
            
            if (recipChap3StatusCode != nil && recipChap3StatusCode!.value == "21" && taxRate != 30)
            {
                self.addErrorMessage(message: "Chapter 3 tax rate must be 30% for unknown recipient (recipient chapter 3 status code 21)", theField: C3TaxRate)
                valid = false
                
            }
        }
        
        
        // Recipients country of residence for tax purposes - check against country code list. Not US. Blank if paying "Unknown recipient" (chap 3 status code = 21 or chap 4 status code = 29)
        if (recipientCountryOfResidence != nil)
        {
            if isUnknownRecipient()
            {
                if recipientCountryOfResidence!.value != ""
                {
                    self.addErrorMessage(message: "Recipient Country of Residence should be blank when paying Unknown Recipent (C3 status code = 21 or C4 status Code = 29)", theField: recipientCountryOfResidence)
                    valid = false
                }
            }
            else if form1042SConstants.countryCodes.contains(recipientCountryOfResidence!.value) == false
            {
                self.addErrorMessage(message: "Recipient Country of Residence is not in the list of country codes", theField: recipientCountryOfResidence)
                valid = false
            }
        }
        
        
        // Chapter 4 tax rate: can only be 0000 or 3000 - handled by regex validation
        
        // Chapter 4 exemption code: 00 if rate is 30%, otherwise match against chap 4 exemption code list
        if (C4ExemptCode != nil && C4TaxRate != nil)
        {
            if (C4ExemptCode!.value == "00")
            {
                if (C4TaxRate!.value != "3000")
                {
                    self.addErrorMessage(message: "Chapter 4 Exemption Code must be 00 if tax rate is 30%", theField: C4ExemptCode)
                    valid = false
                }
            }
            else if (C4ExemptCode!.value != "" && form1042SConstants.chap4ExemptionCodes.contains(C4ExemptCode!.value) == false)
            {
                self.addErrorMessage(message: "Chapter 4 Exemption Code is not in the list of valid chapter 4 exemption codes", theField: C4ExemptCode)
                valid = false
            }
            
            if (recipChap4StatusCode != nil && recipChap4StatusCode!.value == "29" && C4TaxRate!.value != "3000")
            {
                self.addErrorMessage(message: "Chapter 4 tax rate must be 30% for unknown recipient (recipient chapter 4 status code 29)", theField: C4TaxRate)
                valid = false
                
            }
            
        }
        
        // chapter 4 exemption code and tax rate should be blank if chapter indicator is not 4
        // Hmmm - dunno where I got this requirement from - commented out until I can find the source again...
//        if let chapterIndicator = self.findField(byName: "chapInd")
//        {
//            if chapterIndicator.value != "4"
//            {
//                if (C4ExemptCode != nil && C4ExemptCode!.value != "")
//                {
//                    self.addErrorMessage(message: "Chapter 4 Exemption Code must be blank if Chapter Indicator field is not set to 4", column: C4ExemptCode!.fieldIndex)
//                }
//                if (C4TaxRate != nil && C4TaxRate!.value != "")
//                {
//                    self.addErrorMessage(message: "Chapter 4 Tax Rate must be blank if Chapter Indicator field is not set to 4", column: C4TaxRate!.fieldIndex)
//                }
//            }
//        }
        
        
        // LOB Code: may be blank, but if not check against the LOB code list
        if (LOBCode != nil && LOBCode!.value != "")
        {
            if form1042SConstants.LOBCode.contains(LOBCode!.value) == false
            {
                self.addErrorMessage(message: "Limitation on Benefit code is not in the list of valid codes", theField: LOBCode)
                valid = false
                
            }
        }
        
        // Recipient name line 1: if chap 3 status code (field start 786) = 21 or chap 4 status code (field start 788) = 29 then must be "UNKNOWN RECIPIENT" - lines 2 and 3 must then be blank. C3/C4 Tax rate must be 30% as appropriate
        if isUnknownRecipient()
        {
            if recipientNameLine1 != nil && recipientNameLine1!.value != "UNKNOWN RECIPIENT"
            {
                self.addErrorMessage(message: "Receipients Name Line 1 must be UNKNOWN RECIPIENT if C3 status code = 21 or C4 status code = 29", theField: recipientNameLine1)
                valid = false
            }
            
            if (recipientNameLine2 != nil && recipientNameLine2!.value != "")
            {
                self.addErrorMessage(message: "Receipients Name Line 2 must be blank for UNKNOWN RECIPIENT (C3 status code = 21 or C4 status code = 29)", theField: recipientNameLine2)
                valid = false
            }
            
            if (recipientNameLine3 != nil && recipientNameLine3!.value != "")
            {
                self.addErrorMessage(message: "Receipients Name Line 3 must be blank for UNKNOWN RECIPIENT (C3 status code = 21 or C4 status code = 29)", theField: recipientNameLine3)
                valid = false
            }
            
            if (recipientStreetLine1 != nil && recipientStreetLine1!.value != "")
            {
                self.addErrorMessage(message: "Receipients street Line 1 should be blank for UNKNOWN RECIPIENT (C3 status code = 21 or C4 status code = 29)", theField: recipientStreetLine1)
                valid = false
            }
            
            if (recipientStreetLine2 != nil && recipientStreetLine2!.value != "")
            {
                self.addErrorMessage(message: "Receipients street Line 2 should be blank for UNKNOWN RECIPIENT (C3 status code = 21 or C4 status code = 29)", theField: recipientStreetLine2)
                valid = false
            }
            
        }
        
        
        // recipients country code: check against country code list - must not be US, but can be blank
        if crossValidateCountryStateProvinceZipCodes(country: "recipCountryCode", state: "recipStateCode", province: "recipProvinceCode", zip: "recipZipCode", allowUS : true) == false
        {
            valid = false
        }
        
        // Total Withholding Credit: should be US Fed Tax Withheld (field start 359) + withholding by other agents (371) - amount repaid (60). Can be zero
        if (totalWithholdingCredit != nil && USFedTaxWithheld != nil && withholdingByOtherAgents != nil && amountRepaid != nil)
        {
            if let total = Int(totalWithholdingCredit!.value)
            {
                if let USFed = Int(USFedTaxWithheld!.value)
                {
                    if let other = Int(withholdingByOtherAgents!.value)
                    {
                        if let repaid = Int(amountRepaid!.value)
                        {
                            let calc = USFed + other - repaid
                            
                            if (total != calc)
                            {
                                self.addErrorMessage(message: "Total Withholding Credit does not compute (should equal US Fed Tax Withheld + withholding by other agents - amount repaid)", theField: totalWithholdingCredit)
                                valid = false
                            }

                        }
                    }
                }
            }
        }
        
        // Payers Name: if not blank then must be different from WA name - check against W rec maybe - ask stuart
        
        // Payers US TIN: must be filled if payers name is provided
        if (payersName != nil && payersUSTIN != nil)
        {
            if (payersName!.value != "" && payersUSTIN!.value == "")
            {
                self.addErrorMessage(message: "payers US TIN must be provided if payers name is given", theField: payersUSTIN)
                valid = false
            }
        }
        
        // Payers state code: match against state and province code lists - may be blank
        if payersStateCode != nil
        {
            if payersStateCode!.value != "" && form1042SConstants.stateCodes.contains(payersStateCode!.value) == false && form1042SConstants.provinceCodes.contains(payersStateCode!.value) == false
            {
                self.addErrorMessage(message: "payers statecode is not in the list of valid state or province codes", theField: payersStateCode)
                valid = false
                
            }
        }
        
        // amendment number: must be non zero if return type indicator is 1
        if (RTInd != nil && RTInd!.value == "1")
        {
            if (amendmentNumber != nil)
            {
                let amendNum = Int(amendmentNumber!.value)
                
                if amendNum != nil && amendNum == 0
                {
                    self.addErrorMessage(message: "Amendment number must be non zero for amended records (Return Type Indicator = 1)", theField: payersStateCode)
                }
            }
        }
        
        // unique Form identifier: must be unique between Q records - need to check with stuart if this is so
        
        // Amendment Number: check against return type indicator (field start 2)
        if self.checkAmendmentNumAgainstReturnType() == false
        {
            valid = false
        }
        
        
        return valid
    }
    
    
    
    func isUnknownRecipient() -> Bool
    {
        var isUnknown = false
        let recipChap3StatusCode = self.findField(byName: "recipChap3StatusCode")
        let recipChap4StatusCode = self.findField(byName: "recipChap4StatusCode")
        
        if (recipChap3StatusCode != nil && recipChap4StatusCode != nil)
        {
            if (recipChap3StatusCode!.value == "21" || recipChap4StatusCode!.value == "29")
            {
                isUnknown = true
            }
        }
        
        return isUnknown
    }
    
    
    
}
