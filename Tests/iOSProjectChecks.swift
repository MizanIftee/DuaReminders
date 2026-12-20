import Foundation
import ImageIO

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
let catalog = root.appendingPathComponent("DuaReminders/Resources/Assets.xcassets/AppIcon.appiconset")
let contents = try JSONSerialization.jsonObject(with: Data(contentsOf: catalog.appendingPathComponent("Contents.json"))) as! [String: Any]
let images = contents["images"] as! [[String: String]]
let iosIcons = images.filter { $0["platform"] == "ios" }
precondition(iosIcons.count == 1, "The iOS target needs a universal icon")
let iosIcon = iosIcons[0]
precondition(iosIcon["idiom"] == "universal" && iosIcon["size"] == "1024x1024")
let iconURL = catalog.appendingPathComponent(iosIcon["filename"]!)
let source = CGImageSourceCreateWithURL(iconURL as CFURL, nil)!
let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
precondition(image.width == 1024 && image.height == 1024, "iOS icon must be 1024 by 1024")
precondition([CGImageAlphaInfo.none, .noneSkipFirst, .noneSkipLast].contains(image.alphaInfo), "iOS icon must have no alpha channel")
for entry in images {
    precondition(FileManager.default.fileExists(atPath: catalog.appendingPathComponent(entry["filename"]!).path))
}

let project = try PropertyListSerialization.propertyList(
    from: Data(contentsOf: root.appendingPathComponent("DuaReminders.xcodeproj/project.pbxproj")),
    format: nil
) as! [String: Any]
let objects = project["objects"] as! [String: [String: Any]]
let projectObject = objects[project["rootObject"] as! String]!
let projectConfigurations = objects[projectObject["buildConfigurationList"] as! String]!
for configurationID in projectConfigurations["buildConfigurations"] as! [String] {
    let settings = objects[configurationID]!["buildSettings"] as! [String: Any]
    precondition(settings["IPHONEOS_DEPLOYMENT_TARGET"] as? String == "17.0", "Keep the documented iOS minimum in sync")
}
let target = objects.values.first { $0["isa"] as? String == "PBXNativeTarget" && $0["name"] as? String == "DuaReminders" }!
let configurationList = objects[target["buildConfigurationList"] as! String]!
for configurationID in configurationList["buildConfigurations"] as! [String] {
    let settings = objects[configurationID]!["buildSettings"] as! [String: Any]
    precondition(settings["CODE_SIGN_STYLE"] as? String == "Automatic")
    precondition(settings["ASSETCATALOG_COMPILER_APPICON_NAME"] as? String == "AppIcon")
    precondition(settings["INFOPLIST_KEY_CFBundleDisplayName"] as? String == "Dua Reminders")
    precondition(settings["SUPPORTED_PLATFORMS"] as? String == "iphoneos iphonesimulator")
    precondition(settings["TARGETED_DEVICE_FAMILY"] as? String == "1,2")
    let orientations = (settings["INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad"] as! String).split(separator: " ")
    precondition(Set(orientations) == ["UIInterfaceOrientationPortrait", "UIInterfaceOrientationPortraitUpsideDown", "UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"], "iPad multitasking requires all orientations")
}
print("PASS: opaque 1024px iOS icon, asset files, automatic signing, display name, iOS 17 minimum, and iPhone/iPad platforms and orientations")
