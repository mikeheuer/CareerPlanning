import SwiftUI

struct ContactDetailView: View {
    @EnvironmentObject var appState: AppState
    @State var contact: Contact
    @State private var showingEditor = false
    @State private var showingAddInteraction = false
    @State private var newTag = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                profileSection
                strengthSection
                tagsSection
                notesSection
                interactionsSection
            }
            .padding()
        }
        .navigationTitle(contact.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showingEditor = true }
            }
        }
        .sheet(isPresented: $showingEditor) {
            ContactEditorView(mode: .edit(contact))
        }
        .sheet(isPresented: $showingAddInteraction) {
            AddInteractionView(contact: $contact, appState: appState)
        }
    }

    private var profileSection: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.forRelationshipStrength(contact.relationshipStrength).gradient)
                .frame(width: 70, height: 70)
                .overlay {
                    Text(contact.name.initials)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(contact.name)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(contact.title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(contact.organization)
                    .font(.subheadline)
                    .foregroundColor(.blue)

                HStack(spacing: 12) {
                    Label(contact.connectionType.rawValue, systemImage: "link")
                    if let through = contact.connectedThrough {
                        Label("via \(through)", systemImage: "arrow.triangle.branch")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }

    private var strengthSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Relationship Strength")
                    .sectionHeaderStyle()
                Spacer()
                Text("\(contact.relationshipStrength)/10")
                    .font(.headline)
                    .foregroundColor(Color.forRelationshipStrength(contact.relationshipStrength))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 12)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.forRelationshipStrength(contact.relationshipStrength).gradient)
                        .frame(width: geo.size.width * CGFloat(contact.relationshipStrength) / 10.0, height: 12)
                }
            }
            .frame(height: 12)

            if let lastDate = contact.lastInteractionDate {
                HStack {
                    Image(systemName: "clock")
                    Text("Last interaction: \(lastDate.relativeDescription)")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .cardStyle()
    }

    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tags")
                .sectionHeaderStyle()

            FlowLayout(spacing: 8) {
                ForEach(contact.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                }
            }

            HStack {
                TextField("Add tag...", text: $newTag)
                    .textFieldStyle(.roundedBorder)

                Button {
                    guard !newTag.isEmpty else { return }
                    contact.tags.append(newTag)
                    newTag = ""
                    appState.updateContact(contact)
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .disabled(newTag.isEmpty)
            }
        }
        .cardStyle()
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .sectionHeaderStyle()

            if contact.notes.isEmpty {
                Text("No notes yet")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                Text(contact.notes)
                    .font(.subheadline)
            }
        }
        .cardStyle()
    }

    private var interactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Interactions")
                    .sectionHeaderStyle()
                Spacer()
                Button {
                    showingAddInteraction = true
                } label: {
                    Image(systemName: "plus.circle")
                }
            }

            if contact.interactions.isEmpty {
                Text("No interactions logged")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                ForEach(contact.interactions.sorted(by: { $0.date > $1.date })) { interaction in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: iconForInteraction(interaction.type))
                            .foregroundColor(.blue)
                            .frame(width: 24)

                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(interaction.type.rawValue)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Spacer()
                                Text(interaction.date.relativeDescription)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            if !interaction.notes.isEmpty {
                                Text(interaction.notes)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    Divider()
                }
            }
        }
        .cardStyle()
    }

    private func iconForInteraction(_ type: InteractionType) -> String {
        switch type {
        case .meeting: return "person.2"
        case .email: return "envelope"
        case .call: return "phone"
        case .coffee: return "cup.and.saucer"
        case .conference: return "person.3"
        case .linkedin: return "globe"
        case .referral: return "arrow.triangle.branch"
        case .introduction: return "hand.wave"
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var maxHeight: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxHeight = max(maxHeight, y + rowHeight)
        }

        return (CGSize(width: maxWidth, height: maxHeight), positions)
    }
}

// MARK: - Add Interaction View

struct AddInteractionView: View {
    @Binding var contact: Contact
    let appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var type: InteractionType = .meeting
    @State private var date = Date()
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(InteractionType.allCases, id: \.self) { t in
                        Text(t.rawValue).tag(t)
                    }
                }

                DatePicker("Date", selection: $date)

                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }
            .navigationTitle("Log Interaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let interaction = Interaction(date: date, type: type, notes: notes)
                        contact.interactions.append(interaction)
                        contact.lastInteractionDate = date
                        appState.updateContact(contact)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Contact Editor

enum ContactEditorMode {
    case add
    case edit(Contact)
}

struct ContactEditorView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    let mode: ContactEditorMode

    @State private var name = ""
    @State private var title = ""
    @State private var organization = ""
    @State private var email = ""
    @State private var linkedInURL = ""
    @State private var relationshipStrength = 5
    @State private var connectionType: ConnectionType = .professional
    @State private var connectedThrough = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Name", text: $name)
                    TextField("Title", text: $title)
                    TextField("Organization", text: $organization)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("LinkedIn URL", text: $linkedInURL)
                        .textInputAutocapitalization(.never)
                }

                Section("Relationship") {
                    Stepper("Strength: \(relationshipStrength)/10", value: $relationshipStrength, in: 1...10)

                    Picker("Connection Type", selection: $connectionType) {
                        ForEach(ConnectionType.allCases, id: \.self) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }

                    TextField("Connected Through", text: $connectedThrough)
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(isEditing ? "Edit Contact" : "New Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveContact()
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                if case .edit(let contact) = mode {
                    name = contact.name
                    title = contact.title
                    organization = contact.organization
                    email = contact.email
                    linkedInURL = contact.linkedInURL
                    relationshipStrength = contact.relationshipStrength
                    connectionType = contact.connectionType
                    connectedThrough = contact.connectedThrough ?? ""
                    notes = contact.notes
                }
            }
        }
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private func saveContact() {
        switch mode {
        case .add:
            let contact = Contact(
                name: name,
                title: title,
                organization: organization,
                email: email,
                linkedInURL: linkedInURL,
                relationshipStrength: relationshipStrength,
                connectionType: connectionType,
                connectedThrough: connectedThrough.isEmpty ? nil : connectedThrough,
                notes: notes
            )
            appState.addContact(contact)

        case .edit(var contact):
            contact.name = name
            contact.title = title
            contact.organization = organization
            contact.email = email
            contact.linkedInURL = linkedInURL
            contact.relationshipStrength = relationshipStrength
            contact.connectionType = connectionType
            contact.connectedThrough = connectedThrough.isEmpty ? nil : connectedThrough
            contact.notes = notes
            appState.updateContact(contact)
        }
    }
}
