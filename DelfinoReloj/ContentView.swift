import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var reloj: RelojManager
    @State private var mensaje = "Hola Mateos, soy Delfino"

    private let estados: [(String, String)] = [
        ("Listo", "Estoy listo, Mateos"),
        ("A moverse", "A moverse, Mateos"),
        ("A vender", "A vender, K Studio no duerme"),
        ("Dormido", "Modo dormido. Cargame el reloj")
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RadialGradient(colors: [.orange.opacity(0.35), .black],
                           center: .bottom, startRadius: 40, endRadius: 520)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    Image("delfino")
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 330)
                        .shadow(color: .orange.opacity(0.45), radius: 24)

                    Text("DELFINO")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Tu Tamagotchi de K Studio en la muñeca")
                        .foregroundStyle(.white.opacity(0.75))

                    HStack(spacing: 10) {
                        Circle()
                            .fill(reloj.conectado ? Color.green : Color.orange)
                            .frame(width: 12, height: 12)
                        Text(reloj.estado)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        if let bateria = reloj.bateria {
                            Text("\(bateria)%")
                                .font(.headline)
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding()
                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(estados, id: \.0) { estado in
                            Button(estado.0) { reloj.enviarMensaje(estado.1) }
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 52)
                                .background(Color.orange, in: RoundedRectangle(cornerRadius: 16))
                                .foregroundStyle(.black)
                        }
                    }

                    HStack(spacing: 10) {
                        TextField("Mensaje para el reloj", text: $mensaje)
                            .textFieldStyle(.roundedBorder)
                        Button("Enviar") { reloj.enviarMensaje(mensaje) }
                            .font(.headline)
                            .padding(.horizontal, 18)
                            .frame(minHeight: 44)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.black)
                    }

                    Button(reloj.conectado ? "Desconectar" : "Buscar mi Ultra") {
                        reloj.conectado ? reloj.desconectar() : reloj.buscar()
                    }
                    .foregroundStyle(.orange)

                    if !reloj.plataforma.isEmpty {
                        Text("Ultra · plataforma \(reloj.plataforma) · protocolo \(reloj.protocolo)")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.55))
                    }

                    Text("Sin vibración. Solo pantalla, como pediste.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.55))
                }
                .padding(20)
            }
        }
    }
}
