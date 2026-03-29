//
//  main.swift
//  rearrange
//
//  Created by Yuta Yamamoto on 2023/02/08.
//

import Foundation
import ArgumentParser

struct AppPosition: Codable, CustomStringConvertible {
    var x: Int
    var y: Int
    var width: Int
    var height: Int
    var description: String {
        return "\"(\(x), \(y)), \(width)x\(height)\""
    }
}

struct Config: Codable, CustomStringConvertible {
    var targets: Dictionary<String, AppPosition>
    var description: String {
        return "[ \"targets\": \(targets.description) ]"
    }
}

@main
struct Rearrange: ParsableCommand {
    @Option(help: "The configuration file that describes target apps.")
    var conf: String? = nil
    
    mutating func run() throws {
        // ウィンドウ一覧出力
        print(WindowManager.windows() ?? "(No window found)")
        
        // 対象アプリのウィンドウを移動
        if let confFile = conf {
            let data = try Data(contentsOf: URL(fileURLWithPath: confFile))
            let decoder = JSONDecoder()
            let config = try decoder.decode(Config.self, from: data)
            print("Loaded: \(config)")
            for app in config.targets.keys {
                guard let pos = config.targets[app] else { continue }
                WindowManager.move(name: app, x: pos.x, y: pos.y, width: pos.width, height: pos.height)
            }
        }
    }
}
