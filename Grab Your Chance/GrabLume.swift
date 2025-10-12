import Foundation
import SwiftUI

struct GrabEntryScreen: View {
    @StateObject private var loader: GrabWebLoader

    init(loader: GrabWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            GrabWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                GrabProgressIndicator(value: percent)
            case .failure(let err):
                GrabErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                GrabOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct GrabProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            GrabLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct GrabErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct GrabOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
