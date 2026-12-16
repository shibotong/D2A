//
//  D2AFileManager.swift
//  D2A
//
//  Created by Shibo Tong on 16/12/2026.
//

import Foundation
import UIKit

enum ImageFolder: String {
    case item
    case avatar
    case ability
    case teamIcon
    case league
    case hero
}

protocol D2AFileManaging {
    func read(folder: ImageFolder, key: String, fileExtension: FileExtension) -> UIImage?
    
    func save(_ image: UIImage, folder: ImageFolder, key: String, fileExtension: FileExtension) throws
}

class D2AFileManager: D2AFileManaging {
    
    static let shared = D2AFileManager()
    
    private let fileManager: FileManager
    private let docDir: URL
    
    init(fileManager: FileManager = .default,
         groupName: String = GROUP_NAME) {
        self.fileManager = fileManager
        guard let docDir = fileManager.containerURL(forSecurityApplicationGroupIdentifier: groupName) else {
            assertionFailure("\(groupName) doesn't exist for file manager")
            self.docDir = fileManager.temporaryDirectory
            return
        }
        self.docDir = docDir
    }
    
    func read(folder: ImageFolder, key: String, fileExtension: FileExtension) -> UIImage? {
        let imageURL = docDir.appendingPathComponent(folder.rawValue).appendingPathComponent("\(key).\(fileExtension.rawValue)", isDirectory: false)
        return UIImage(contentsOfFile: imageURL.path)
    }
    
    func save(_ image: UIImage, folder: ImageFolder, key: String, fileExtension: FileExtension) throws {
        let imageFolder = docDir.appendingPathComponent(folder.rawValue)
        try fileManager.createDirectory(
            at: imageFolder,
            withIntermediateDirectories: true,
            attributes: nil)
        let imageURL = imageFolder.appendingPathComponent("\(key).\(fileExtension)", isDirectory: false)
        var imageData: Data?
        if fileExtension == .jpg {
            imageData = image.jpegData(compressionQuality: 1.0)
        }
        if fileExtension == .png {
            imageData = image.pngData()
        }
        try imageData?.write(to: imageURL)
    }
}
