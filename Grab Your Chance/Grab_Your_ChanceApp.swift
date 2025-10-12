//
//  Grab_Your_ChanceApp.swift
//  Grab Your Chance


import SwiftUI

@main
struct Grab_Your_ChanceApp: App {
    @UIApplicationDelegateAdaptor(GrabAppDelegate.self) private var appDelegate
    var body: some Scene {
        WindowGroup {
            GrabGameInitialView()
        }
    }
}
