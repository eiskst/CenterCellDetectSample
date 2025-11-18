//
//  ContentView.swift
//  CenterCellDetectSample
//
//  Created by Eisuke Sato on 2025/11/15.
//

import SwiftUI

struct Item: Identifiable, Hashable {
    let id: UUID = UUID()
    let title: String
}

struct ListRowPositionKey: PreferenceKey {
    static var defaultValue: [Item: CGFloat] = [:]
    
    static func reduce(value: inout [Item: CGFloat], nextValue: () -> [Item: CGFloat]) {
        value.merge(nextValue()) { $1 }
    }
}

struct ContentView: View {
    @State var items: [Item] = Array(1...20).map { .init(title: "Item \($0)") }
    @State var centerItem: Item?
    
    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 100)
            
            list()
            
            Rectangle()
                .frame(height: 100)
        }
    }
}

// MARK: - ViewBuilder
private extension ContentView {
    @ViewBuilder
    func list() -> some View {
        GeometryReader { geometry in
            List {
                ForEach(items) { item in
                    itemCell(item: item)
                }
            }
            .listStyle(.plain)
            .coordinateSpace(name: "list")
            .onPreferenceChange(ListRowPositionKey.self) { positions in
                findCenterItem(positions: positions, center: geometry.frame(in: .global).midY)
            }
            .overlay {
                guideLine()
            }
        }
    }
    
    @ViewBuilder
    func itemCell(item: Item) -> some View {
        Text(item.title)
            .padding()
            .listRowBackground(centerItem == item ? Color.blue : Color.white)
            .overlay {
                GeometryReader { geometry in
                    Color.clear
                        .preference(
                            key: ListRowPositionKey.self,
                            value: [item: geometry.frame(in: .named("list")).midY])
                }
            }
    }
    
    @ViewBuilder
    func guideLine() -> some View {
        ZStack {
            Rectangle()
                .stroke(lineWidth: 5)
                .foregroundStyle(.red)
            
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.red)
        }
    }
}

// MARK: - Functions
private extension ContentView {
    func findCenterItem(positions: [Item: CGFloat], center: CGFloat) {
        let closestItem = positions.min { abs($0.value - center) < abs($1.value - center) }
        
        if let item = closestItem {
            centerItem = item.key
        }
    }
}

#Preview {
    ContentView()
}
