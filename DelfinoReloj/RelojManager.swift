import CoreBluetooth
import Foundation

/// Puente Bluetooth para el smartwatch Ultra compatible con HryFine.
/// Protocolo verificado en el reloj de Mateos:
/// - Nordic UART 6E400001, escritura 6E400002, respuestas 6E400003.
/// - Plataforma 10000004, protocolo 10000.
/// - Sin vibración: Delfino solo aparece en pantalla.
final class RelojManager: NSObject, ObservableObject {
    @Published var estado = "Buscando tu reloj Ultra…"
    @Published var conectado = false
    @Published var bateria: Int?
    @Published var ultimoMensaje = ""
    @Published var plataforma = ""
    @Published var firmware = ""
    @Published var protocolo = ""

    private var central: CBCentralManager!
    private var periferico: CBPeripheral?
    private var escritura: CBCharacteristic?
    private var respuestas: CBCharacteristic?
    private var bateriaChar: CBCharacteristic?

    private let uartService = CBUUID(string: "6E400001-B5A3-F393-E0A9-E50E24DCCA9F")
    private let uartWrite = CBUUID(string: "6E400002-B5A3-F393-E0A9-E50E24DCCA9F")
    private let uartNotify = CBUUID(string: "6E400003-B5A3-F393-E0A9-E50E24DCCA9F")
    private let batteryService = CBUUID(string: "180F")
    private let batteryLevel = CBUUID(string: "2A19")
    private let infoService = CBUUID(string: "180A")
    private let platformChar = CBUUID(string: "2A25")
    private let firmwareChar = CBUUID(string: "2A26")
    private let protocolChar = CBUUID(string: "2A27")

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: nil)
    }

    func buscar() {
        guard central.state == .poweredOn else {
            estado = "Prendé el Bluetooth del iPhone"
            return
        }
        estado = "Buscando tu reloj Ultra…"
        central.scanForPeripherals(withServices: nil, options: nil)
    }

    func desconectar() {
        if let periferico { central.cancelPeripheralConnection(periferico) }
    }

    /// Mensaje visible en la pantalla del reloj, sin vibración.
    func enviarMensaje(_ texto: String) {
        let limpio = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !limpio.isEmpty else { return }
        var payload: [UInt8] = [13, 0, 0] // 13 = otras apps
        payload += Array("Delfino:\(limpio)".utf8.prefix(193))
        enviar(trama(cmd: 0x02, key: 0x12, payload: payload))
        ultimoMensaje = limpio
    }

    private func vincularYApagarVibracion() {
        // Vinculación con ID propio de Delfino.
        enviar(trama(cmd: 0x03, key: 0x00, payload: Array("DE1F1000".utf8)))
        // Vibración apagada, pedido expreso de Mateos.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            guard let self else { return }
            self.enviar(self.trama(cmd: 0x02, key: 0x08, payload: [0x00]))
        }
    }

    private func trama(cmd: UInt8, key: UInt8, payload: [UInt8]) -> Data {
        let length = payload.count + 5
        var bytes: [UInt8] = [
            0xDF,
            UInt8((length >> 8) & 0xFF), UInt8(length & 0xFF),
            0, // checksum
            cmd, 0x10, key,
            UInt8((payload.count >> 8) & 0xFF), UInt8(payload.count & 0xFF)
        ] + payload
        bytes[3] = UInt8(bytes.reduce(0) { ($0 + Int($1)) & 0xFF })
        return Data(bytes)
    }

    private func enviar(_ data: Data) {
        guard let periferico, let escritura else {
            estado = "Primero conectá el reloj"
            return
        }
        let mtu = max(20, periferico.maximumWriteValueLength(for: .withoutResponse))
        var offset = 0
        while offset < data.count {
            let end = min(offset + mtu, data.count)
            periferico.writeValue(data.subdata(in: offset..<end), for: escritura, type: .withoutResponse)
            offset = end
        }
    }
}

extension RelojManager: CBCentralManagerDelegate, CBPeripheralDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn { buscar() }
        else { estado = "Bluetooth no disponible" }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        let nombre = peripheral.name ?? ""
        let fabricante = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data
        let firmaHryFine = fabricante?.suffix(2) == Data([0x12, 0x34])
        guard nombre == "Ultra" || firmaHryFine else { return }

        central.stopScan()
        periferico = peripheral
        peripheral.delegate = self
        estado = "Encontré tu Ultra. Conectando…"
        central.connect(peripheral, options: nil)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        conectado = true
        estado = "Conectado. Delfino ya está en tu muñeca"
        peripheral.discoverServices([uartService, batteryService, infoService])
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        conectado = false
        escritura = nil
        estado = "Reloj desconectado"
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        for service in peripheral.services ?? [] {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        for characteristic in service.characteristics ?? [] {
            switch characteristic.uuid {
            case uartWrite:
                escritura = characteristic
                vincularYApagarVibracion()
            case uartNotify:
                respuestas = characteristic
                peripheral.setNotifyValue(true, for: characteristic)
            case batteryLevel:
                bateriaChar = characteristic
                peripheral.readValue(for: characteristic)
                peripheral.setNotifyValue(true, for: characteristic)
            case platformChar, firmwareChar, protocolChar:
                peripheral.readValue(for: characteristic)
            default:
                break
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        if characteristic.uuid == batteryLevel, let value = characteristic.value?.first {
            bateria = Int(value)
        }
        if let data = characteristic.value,
           let texto = String(data: data, encoding: .utf8) {
            switch characteristic.uuid {
            case platformChar: plataforma = texto
            case firmwareChar: firmware = texto
            case protocolChar: protocolo = texto
            default: break
            }
        }
    }
}
