//
//  D2AFileManagerTests.swift
//  D2A
//
//  Created by Shibo Tong on 16/12/2026.
//

import Testing
import Foundation
import UIKit
@testable import D2A

class D2AFileManagerTests {
    
    static let groupName = "Unit_Test"
    
    let fileManager: D2AFileManager
    private let imageKey = "unit_test_key"
    private let temporaryDirectory: URL
    
    init() {
        let temporaryDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)

        try! FileManager.default.createDirectory(
            at: temporaryDirectory,
            withIntermediateDirectories: true
        )
        self.fileManager = D2AFileManager(
            groupName: "group.com.example.test",
            containerURLProvider: { _ in
                temporaryDirectory
            }
        )
        self.temporaryDirectory = temporaryDirectory
    }
    
    deinit {
        try? FileManager.default.removeItem(at: temporaryDirectory)
    }
    
    @Test
    func `test read file when doesnt exist`() {
        let result = fileManager.read(folder: .hero, key: imageKey, fileExtension: .png)
        #expect(result == nil)
    }
    
    @Test
    func `test read file when exists`() throws {
        let image = makeTestImage()
        let folder = ImageFolder.hero
        let fileExtension = FileExtension.png
        try fileManager.save(image, folder: folder, key: imageKey, fileExtension: fileExtension)
        let result = fileManager.read(folder: .hero, key: imageKey, fileExtension: fileExtension)
        #expect(result != nil)
    }
    
    @Test("Test save image creates file", arguments: [FileExtension.png, FileExtension.jpg])
    func testSaveImageCreatesFile(fileExtension: FileExtension) throws {
        let image = makeTestImage()
        let folder = ImageFolder.hero
        try fileManager.save(image, folder: folder, key: imageKey, fileExtension: fileExtension)
        let fileURL = temporaryDirectory
            .appendingPathComponent(folder.rawValue)
            .appendingPathComponent("\(imageKey).\(fileExtension.rawValue)")

        #expect(FileManager.default.fileExists(atPath: fileURL.path) == true)
    }
    
    // MARK: Utitilies
    
    private func makeTestImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 10, height: 10)
        )

        return renderer.image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
        }
    }
}
