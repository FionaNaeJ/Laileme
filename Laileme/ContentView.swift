//
//  ContentView.swift
//  Laileme
//
//  Created by ByteDance on 2026/1/16.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var authService = AuthService.shared

    var body: some View {
        Group {
            if authService.isLoading {
                // 启动加载
                LaunchView()
            } else if !authService.isAuthenticated {
                // 未登录
                SignInView()
            } else if authService.currentUser?.circleId == nil {
                // 已登录但未加入圈子
                CircleEntryView()
            } else {
                // 已登录且已加入圈子
                HomeView()
            }
        }
    }
}

struct LaunchView: View {
    var body: some View {
        VStack {
            Text("🙋")
                .font(.system(size: 60))
            ProgressView()
                .padding(.top, 20)
        }
    }
}

#Preview {
    ContentView()
}
