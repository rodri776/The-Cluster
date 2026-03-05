import SwiftUI

struct ProfilePopup: View {
    var onDismiss: () -> Void
    @StateObject private var viewModel = GraphViewModel()
    
    private var savedCategories: [SavedCategory] {
        viewModel.getSavedDatapointsByCategory()
    }
    
    // All datapoints with their categories
    private var allDatapoints: [(datapoint: SavedDatapoint, category: SavedCategory)] {
        var result: [(SavedDatapoint, SavedCategory)] = []
        
        for category in savedCategories {
            for datapoint in category.datapoints {
                result.append((datapoint, category))
            }
        }
        
        return result
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Header with close button
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: "circle.hexagongrid")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(Color("SavedGreen"))
                    
                    Text("Your Datapoints")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button(action: { onDismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.accentColor)
                }
                .accessibilityLabel("Close")
                .accessibilityHint("Dismisses your profile")
            }
            
            if viewModel.savedDatapointsCount == 0 {
                emptyStateView
                    .padding(.vertical, 40)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Datapoint chips
                        datapointChipsSection
                        
                        // Category reference key
                        categoryReferenceKey
                    }
                }
                .frame(maxHeight: 400)
            }
        }
        .padding(24)
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.clear)
                    .glassEffect(.regular, in: .rect(cornerRadius: 20))
            } else {
                // Fallback for older iOS versions
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(uiColor: .systemBackground).opacity(0.9))
                    .background(
                        .regularMaterial,
                        in: RoundedRectangle(cornerRadius: 20)
                    )
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var datapointChipsSection: some View {
        FlowLayout(spacing: 10) {
            ForEach(allDatapoints, id: \.datapoint.id) { item in
                DatapointChip(
                    datapoint: item.datapoint,
                    category: item.category
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var categoryReferenceKey: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("CATEGORIES")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
                .tracking(1)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(savedCategories) { category in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(category.color)
                            .frame(width: 10, height: 10)
                        
                        Text(category.name.uppercased())
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.8))
                        
                        Spacer()
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(uiColor: .secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.crop.circle.badge.questionmark")
                .font(.system(size: 72, weight: .light))
                .foregroundColor(.secondary)
            
            Text("No Datapoints Yet")
                .font(.system(size: 24, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            
            Text("Start exploring the graph to save datapoints that describe you")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

// MARK: - Datapoint Chip

struct DatapointChip: View {
    let datapoint: SavedDatapoint
    let category: SavedCategory
    
    // Format the category label to show after the datapoint name
    private var categoryLabel: String {
        if let subSub = datapoint.subSubcategory {
            return subSub.uppercased()
        } else {
            return datapoint.subcategory.uppercased()
        }
    }
    
    var body: some View {
        HStack(spacing: 6) {
            // Main label
            Text(datapoint.label.uppercased())
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
            
            // Category label
            Text(categoryLabel)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 25)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(category.color.opacity(0.25))
                .overlay(
                    Capsule()
                        .stroke(category.color.opacity(0.5), lineWidth: 1.5)
                )
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(datapoint.label), \(category.name) \(categoryLabel)")
    }
}

// MARK: - FlowLayout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let containerWidth = proposal.replacingUnspecifiedDimensions().width
        let result = FlowResult(
            in: containerWidth,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            var maxLineWidth: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                // Check if this item would exceed the width
                if currentX + size.width > maxWidth && currentX > 0 {
                    // Record the width of this line
                    maxLineWidth = max(maxLineWidth, currentX - spacing)
                    
                    // Move to next line
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                
                currentX += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }
            
            // Don't forget the last line
            maxLineWidth = max(maxLineWidth, currentX - spacing)
            
            self.size = CGSize(width: maxLineWidth, height: currentY + lineHeight)
        }
    }
}

#Preview {
    ProfilePopup(onDismiss: {})
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.3))
}
