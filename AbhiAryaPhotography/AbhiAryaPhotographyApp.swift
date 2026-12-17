import SwiftUI

@main
struct AbhiAryaPhotographyApp: App {
    var body: some Scene {
        WindowGroup {
            StudioTabView()
                .preferredColorScheme(.light)
        }
    }
}

extension Color {
    static let studioBlue = Color(red: 0.0 / 255.0, green: 7.0 / 255.0, blue: 106.0 / 255.0)
    static let webpageIvory = Color(red: 244.0 / 255.0, green: 241.0 / 255.0, blue: 234.0 / 255.0)
    static let studioGold = Color(red: 190.0 / 255.0, green: 157.0 / 255.0, blue: 105.0 / 255.0)
}

struct StudioTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }

            NavigationStack {
                GalleryView()
            }
            .tabItem {
                Label("Gallery", systemImage: "camera")
            }

            NavigationStack {
                ServicesView()
            }
            .tabItem {
                Label("Services", systemImage: "photo")
            }

            NavigationStack {
                BookingView()
            }
            .tabItem {
                Label("Booking", systemImage: "calendar")
            }

            NavigationStack {
                MoreView()
            }
            .tabItem {
                Label("More", systemImage: "ellipsis.circle")
            }
        }
        .tint(.studioBlue)
    }
}

struct SectionHeading: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(Color.studioBlue)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct StudioButton: View {
    let title: String
    var icon = "arrow.right"

    var body: some View {
        HStack {
            Text(title)
                .fontWeight(.semibold)

            Image(systemName: icon)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.studioBlue)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct PhotoPlaceholder: View {
    let symbol: String
    let title: String

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.studioBlue, Color.studioBlue.opacity(0.72)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 42))
                    .foregroundStyle(Color.studioGold)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
            }
        }
        .frame(height: 190)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct HomeView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 26) {
                ZStack(alignment: .bottomLeading) {
                    PhotoPlaceholder(
                        symbol: "camera.aperture",
                        title: "Photography & Creativity"
                    )
                    .frame(height: 340)

                    LinearGradient(
                        colors: [.clear, .black.opacity(0.8)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    VStack(alignment: .leading, spacing: 14) {
                        Text("ABHI ARYA")
                            .font(.caption)
                            .tracking(4)
                            .foregroundStyle(Color.studioGold)

                        Text("Capturing Life's\nMost Beautiful Moments.")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(.white)

                        Text("Professional photography with passion, creativity and elegance.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))

                        NavigationLink(destination: BookingView()) {
                            StudioButton(title: "Book an Appointment")
                        }
                    }
                    .padding(22)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(
                        title: "Welcome to Our Studio",
                        subtitle: "Photography that tells your story."
                    )

                    Text("""
                    Welcome to Abhi Arya Photographer Studio. We specialise in capturing genuine emotions, beautiful portraits and unforgettable memories.

                    Every photograph is created with creativity, care and attention to detail.
                    """)
                    .foregroundStyle(.secondary)
                    .lineSpacing(5)
                }

                VStack(alignment: .leading, spacing: 16) {
                    SectionHeading(
                        title: "Our Photography",
                        subtitle: "Discover our professional services."
                    )

                    ServiceCard(
                        title: "Wedding Photography",
                        description: "Preserve your most special day.",
                        symbol: "heart"
                    )

                    ServiceCard(
                        title: "Family Photography",
                        description: "Beautiful portraits and family memories.",
                        symbol: "person.3"
                    )

                    ServiceCard(
                        title: "Professional Headshots",
                        description: "Confident and professional portraits.",
                        symbol: "person.crop.square"
                    )
                }

                NavigationLink(destination: GalleryView()) {
                    StudioButton(title: "Explore Our Portfolio")
                }
            }
            .padding()
        }
        .background(Color.webpageIvory)
        .navigationTitle("Abhi Arya Studio")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ServiceCard: View {
    let title: String
    let description: String
    let symbol: String

    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: symbol)
                .font(.title)
                .foregroundStyle(Color.studioGold)
                .frame(width: 60, height: 60)
                .background(Color.studioBlue)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.studioBlue)

                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(.white.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct GalleryCategory: Identifiable {
    let title: String
    let symbol: String

    var id: String { title }
}

struct GalleryView: View {
    private let categories = [
        GalleryCategory(title: "Wedding Photography", symbol: "heart"),
        GalleryCategory(title: "Family Portraits", symbol: "person.3"),
        GalleryCategory(title: "Professional Headshots", symbol: "person.crop.square"),
        GalleryCategory(title: "Special Events", symbol: "sparkles")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeading(
                    title: "Our Portfolio",
                    subtitle: "A collection of moments and memories."
                )

                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 15
                ) {
                    ForEach(categories) { category in
                        VStack(alignment: .leading, spacing: 8) {
                            PhotoPlaceholder(symbol: category.symbol, title: category.title)

                            Text(category.title)
                                .font(.headline)
                                .foregroundStyle(Color.studioBlue)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color.webpageIvory)
        .navigationTitle("Gallery")
    }
}

struct ServicesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeading(
                    title: "Photography Services",
                    subtitle: "Professional photography for every occasion."
                )

                ServiceCard(
                    title: "Wedding Photography",
                    description: "Beautiful storytelling for your wedding day.",
                    symbol: "heart"
                )

                ServiceCard(
                    title: "Family Photography",
                    description: "Capture the people who matter most.",
                    symbol: "person.3"
                )

                ServiceCard(
                    title: "Portrait Photography",
                    description: "Creative and timeless individual portraits.",
                    symbol: "person.crop.rectangle"
                )

                ServiceCard(
                    title: "Professional Headshots",
                    description: "Professional images for your career and brand.",
                    symbol: "person.crop.square"
                )

                ServiceCard(
                    title: "Special Events",
                    description: "Capture important celebrations and events.",
                    symbol: "sparkles"
                )

                NavigationLink(destination: BookingView()) {
                    StudioButton(title: "Book Your Session")
                }
            }
            .padding()
        }
        .background(Color.webpageIvory)
        .navigationTitle("Our Services")
    }
}

struct PricingView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeading(
                    title: "Our Price Plans",
                    subtitle: "Choose your photography experience."
                )

                PriceCard(
                    title: "Wedding Photography",
                    price: "Enquire",
                    description: "Wedding day photography and memorable moments."
                )

                PriceCard(
                    title: "Family Photography & Portraits",
                    price: "£1450",
                    description: "Professional family portraits and beautiful memories."
                )

                NavigationLink(destination: BookingView()) {
                    StudioButton(title: "Book Now")
                }
            }
            .padding()
        }
        .background(Color.webpageIvory)
        .navigationTitle("Pricing")
    }
}

struct PriceCard: View {
    let title: String
    let price: String
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text(price)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Color.studioGold)

            Text(description)
                .foregroundStyle(.white.opacity(0.85))

            Text("Contact us for package details.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(Color.studioBlue)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct BookingView: View {
    @State private var customerName = ""
    @State private var email = ""
    @State private var selectedService = "Family Photography"
    @State private var appointmentDate = Date()
    @State private var appointmentTime = "10:00 AM"
    @State private var notes = ""
    @State private var showConfirmation = false

    private let services = [
        "Wedding Photography",
        "Family Photography",
        "Portrait Photography",
        "Professional Headshots",
        "Special Events"
    ]

    private let times = [
        "09:00 AM",
        "10:00 AM",
        "11:00 AM",
        "12:00 PM",
        "01:00 PM",
        "02:00 PM",
        "03:00 PM",
        "04:00 PM"
    ]

    private var canSubmit: Bool {
        BookingFormValidation.isValidName(customerName)
            && BookingFormValidation.isValidEmail(email)
    }

    var body: some View {
        Form {
            Section("Your Details") {
                TextField("Full Name", text: $customerName)

                TextField("Email Address", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
            }

            Section("Photography Service") {
                Picker("Select Service", selection: $selectedService) {
                    ForEach(services, id: \.self) { service in
                        Text(service)
                    }
                }
            }

            Section("Appointment Date") {
                DatePicker(
                    "Select Date",
                    selection: $appointmentDate,
                    in: Date()...,
                    displayedComponents: .date
                )
            }

            Section("Appointment Time") {
                Picker("Select Time", selection: $appointmentTime) {
                    ForEach(times, id: \.self) { time in
                        Text(time)
                    }
                }
            }

            Section("Additional Information") {
                TextField(
                    "Tell us about your requirements",
                    text: $notes,
                    axis: .vertical
                )
                .lineLimit(3...5)
            }

            Section {
                Button {
                    showConfirmation = true
                } label: {
                    Text("Submit Booking Request")
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.studioBlue)
                .disabled(!canSubmit)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.webpageIvory)
        .navigationTitle("Book an Appointment")
        .alert("Booking Request", isPresented: $showConfirmation) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("""
            Thank you, \(customerName).

            Your \(selectedService) request has been prepared for \(appointmentDate.formatted(date: .abbreviated, time: .omitted)) at \(appointmentTime).

            This is a request only, not a confirmed appointment. Please contact the studio for confirmation.
            """)
        }
    }
}

struct BlogView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PhotoPlaceholder(
                    symbol: "camera.aperture",
                    title: "Photography Stories"
                )
                .frame(height: 230)

                Text("Capturing Life's Milestones")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.studioBlue)

                Text("""
                Great photography is about more than taking pictures. It is about capturing genuine emotions, preserving meaningful memories and telling beautiful stories through images.

                At Abhi Arya Photographer Studio, every photograph is created with creativity, care and attention to detail.

                Explore wedding stories, family moments, professional portraits and photography inspiration.
                """)
                .foregroundStyle(.secondary)
                .lineSpacing(6)
            }
            .padding()
        }
        .background(Color.webpageIvory)
        .navigationTitle("Photography Blog")
    }
}

struct MoreView: View {
    var body: some View {
        List {
            NavigationLink("Photography Blog") {
                BlogView()
            }

            NavigationLink("Pricing & Packages") {
                PricingView()
            }

            NavigationLink("Contact Us") {
                ContactView()
            }

            NavigationLink("About Our Studio") {
                AboutView()
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.webpageIvory)
        .navigationTitle("Explore More")
    }
}

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeading(
                    title: "About Our Studio",
                    subtitle: "Creativity. Passion. Timeless memories."
                )

                PhotoPlaceholder(
                    symbol: "camera",
                    title: "Abhi Arya Photographer Studio"
                )

                Text("""
                We believe every photograph tells a story.

                Our studio is dedicated to creating beautiful wedding photographs, family portraits, professional headshots and event photography.

                Our goal is to preserve your special moments with creativity and professionalism.
                """)
                .foregroundStyle(.secondary)
                .lineSpacing(6)
            }
            .padding()
        }
        .background(Color.webpageIvory)
        .navigationTitle("About Us")
    }
}

struct ContactView: View {
    private let emailAddress = "waspish_biters2a@icloud.com"
    private let phoneNumber = "07475731231"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeading(
                    title: "Let's Create Something Timeless",
                    subtitle: "We would love to hear about your photography plans."
                )

                VStack(alignment: .leading, spacing: 16) {
                    Label("Email", systemImage: "envelope.fill")
                        .foregroundStyle(Color.studioBlue)

                    Link(
                        emailAddress,
                        destination: URL(string: "mailto:\(emailAddress)")!
                    )
                    .foregroundStyle(Color.studioBlue)

                    Divider()

                    Label("Phone", systemImage: "phone.fill")
                        .foregroundStyle(Color.studioBlue)

                    Link(
                        phoneNumber,
                        destination: URL(string: "tel:\(phoneNumber)")!
                    )
                    .foregroundStyle(Color.studioBlue)
                }
                .padding()
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                NavigationLink(destination: BookingView()) {
                    StudioButton(title: "Book an Appointment")
                }
            }
            .padding()
        }
        .background(Color.webpageIvory)
        .navigationTitle("Contact Us")
    }
}
