//
//  IntentsTools.swift
//  Intents
//

import AppIntents

// MARK: - Numbers

@available(iOS 27.3, *)
extension GenerateNumberInRange: ToolIntent {}

@available(iOS 27.3, *)
extension GenerateNumberSequence: ToolIntent {}

// MARK: - Text

@available(iOS 27.3, *)
extension GenerateWord: ToolIntent {}

@available(iOS 27.3, *)
extension GenerateLoremIpsum: ToolIntent {}

@available(iOS 27.3, *)
extension SelectLetter: ToolIntent {}

@available(iOS 27.3, *)
extension SelectWord: ToolIntent {}

@available(iOS 27.3, *)
extension SelectWordFromText: ToolIntent {}

@available(iOS 27.3, *)
extension SelectEmoji: ToolIntent {}

@available(iOS 27.3, *)
extension ShuffleLetters: ToolIntent {}

// MARK: - Security

@available(iOS 27.3, *)
extension GeneratePassword: ToolIntent {}

@available(iOS 27.3, *)
extension GeneratePassphrase: ToolIntent {}

// MARK: - Simulators

@available(iOS 27.3, *)
extension FlipCoin: ToolIntent {}

@available(iOS 27.3, *)
extension RollDice: ToolIntent {}

@available(iOS 27.3, *)
extension DrawCard: ToolIntent {}

// MARK: - Developer

@available(iOS 27.3, *)
extension GenerateUUIDv4: ToolIntent {}

@available(iOS 27.3, *)
extension GenerateUUIDv7: ToolIntent {}

@available(iOS 27.3, *)
extension Base64Encode: ToolIntent {}

@available(iOS 27.3, *)
extension Base64Decode: ToolIntent {}

@available(iOS 27.3, *)
extension URLEncode: ToolIntent {}

@available(iOS 27.3, *)
extension URLDecode: ToolIntent {}

@available(iOS 27.3, *)
extension FormatJSON: ToolIntent {}

// MARK: - List Tools

@available(iOS 27.3, *)
extension SelectItemFromList: ToolIntent {}

@available(iOS 27.3, *)
extension SelectGroupFromList: ToolIntent {}

@available(iOS 27.3, *)
extension ShuffleList: ToolIntent {}

@available(iOS 27.3, *)
extension SortList: ToolIntent {}

@available(iOS 27.3, *)
extension GroupList: ToolIntent {}

// MARK: - Dictionaries

@available(iOS 27.3, *)
extension ShuffleDictionary: ToolIntent {}

@available(iOS 27.3, *)
extension SortDictionary: ToolIntent {}

// MARK: - Date & Time

@available(iOS 27.3, *)
extension SelectDate: ToolIntent {}

@available(iOS 27.3, *)
extension SelectTime: ToolIntent {}

@available(iOS 27.3, *)
extension PickMonth: ToolIntent {}

@available(iOS 27.3, *)
extension PickDayOfWeek: ToolIntent {}

// MARK: - Others

@available(iOS 27.3, *)
extension GenerateColor: ToolIntent {}

@available(iOS 27.3, *)
extension GenerateCoordinates: ToolIntent {}

@available(iOS 27.3, *)
extension SelectCountry: ToolIntent {}

@available(iOS 27.3, *)
extension GenerateHash: ToolIntent {}

@available(iOS 27.3, *)
extension GenerateRandomToken: ToolIntent {}

@available(iOS 27.3, *)
extension ConvertUnixTimestamp: ToolIntent {}

@available(iOS 27.3, *)
extension CalculateCIDR: ToolIntent {}
