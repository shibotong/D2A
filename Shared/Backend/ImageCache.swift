//
//  ImageCache.swift
//  D2A
//
//  Created by Shibo Tong on 27/11/2022.
//

import Foundation
import UIKit
import Mocking

enum ImageCacheType: String {
    case item
    case avatar
    case ability
    case teamIcon
    case league
}

enum FileExtension: String {
    case jpg
    case png
}

@Mocked(compilationCondition: .debug)
protocol ImageProviding {
    func read(type: ImageCacheType, id: String, fileExtension: FileExtension) -> UIImage?
    func save(_ image: UIImage, type: ImageCacheType, id: String, fileExtension: FileExtension)
    func load(urlString: String) async -> UIImage?
}

extension ImageProviding {
    func read(type: ImageCacheType, id: String) -> UIImage? {
        return read(type: type, id: id, fileExtension: .jpg)
    }
    
    func save(_ image: UIImage, type: ImageCacheType, id: String) {
        save(image, type: type, id: id, fileExtension: .jpg)
    }
}

class ImageProvider: ImageProviding {
    static let shared = ImageProvider()
    
    private let fileManager: any D2AFileManaging
    private let logger: D2ALogger
    
    init(fileManager: D2AFileManaging = D2AFileManager.shared,
         logger: D2ALogger = .shared) {
        self.fileManager = fileManager
        self.logger = logger
    }
    
    func read(type: ImageCacheType, id: String, fileExtension: FileExtension) -> UIImage? {
        let folder: ImageFolder
        switch type {
        case .item:
            folder = .item
        case .avatar:
            folder = .avatar
        case .ability:
            folder = .ability
        case .teamIcon:
            folder = .teamIcon
        case .league:
            folder = .league
        }
        return fileManager.read(folder: folder, key: id, fileExtension: fileExtension)
    }
    
    func save(_ image: UIImage, type: ImageCacheType, id: String, fileExtension: FileExtension) {
        let folder: ImageFolder
        switch type {
        case .item:
            folder = .item
        case .avatar:
            folder = .avatar
        case .ability:
            folder = .ability
        case .teamIcon:
            folder = .teamIcon
        case .league:
            folder = .league
        }
        try? fileManager.save(image, folder: folder, key: id, fileExtension: fileExtension)
    }
    
    func load(urlString: String) async -> UIImage? {
        guard let url = URL(string: urlString),
              let (newImageData, _) = try? await URLSession.shared.data(from: url),
              let newImage = UIImage(data: newImageData) else {
            return nil
        }
        return newImage
    }
}
