//
//  AuthView.swift
//  Mosstroyinform
//
//  Created by Artem Krasnov on 08.01.2026.
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var isLogin = true
    
    var body: some View {
        VStack {
            if isLogin {
                LoginView(switchToRegister: { isLogin = false })
            } else {
                RegisterView(switchToLogin: { isLogin = true })
            }
        }
    }
}
