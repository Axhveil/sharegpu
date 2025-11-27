import socket
import struct
import pickle
import threading
import time
from colorama import Fore, Style

# Protocol: [Header: 4 bytes length] + [Payload: Bytes]

class P2PBridge:
    def __init__(self, port=5000):
        self.host = '0.0.0.0'
        self.port = port
        self.socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        self.running = False
        self.incoming_data_callback = None

    def start_server(self, callback):
        """Starts the listener thread."""
        self.incoming_data_callback = callback
        self.socket.bind((self.host, self.port))
        self.socket.listen(5)
        self.running = True
        
        thread = threading.Thread(target=self._listen_loop)
        thread.daemon = True
        thread.start()
        print(f"{Fore.CYAN}[P2P] Listening on port {self.port}{Style.RESET_ALL}")

    def _listen_loop(self):
        while self.running:
            try:
                client_sock, addr = self.socket.accept()
                # Handle client in a separate thread to be non-blocking
                client_thread = threading.Thread(target=self._handle_client, args=(client_sock, addr))
                client_thread.start()
            except Exception as e:
                if self.running:
                    print(f"{Fore.RED}[P2P Error] {e}{Style.RESET_ALL}")

    def _handle_client(self, conn, addr):
        try:
            # Read 4-byte header (length)
            header = conn.recv(4)
            if not header:
                return
            
            data_len = struct.unpack('!I', header)[0]
            
            # Read payload
            data = b''
            while len(data) < data_len:
                packet = conn.recv(4096)
                if not packet:
                    break
                data += packet
            
            # Deserialize
            payload = pickle.loads(data)
            
            if self.incoming_data_callback:
                self.incoming_data_callback(payload, addr)
                
        except Exception as e:
            print(f"{Fore.RED}[P2P Receive Error] {e}{Style.RESET_ALL}")
        finally:
            conn.close()

    def send_data(self, target_ip, target_port, data):
        """Sends a python object (Tensor/Dict) to a target."""
        try:
            serialized = pickle.dumps(data)
            length = len(serialized)
            header = struct.pack('!I', length)
            
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            s.connect((target_ip, target_port))
            s.sendall(header + serialized)
            s.close()
            print(f"{Fore.GREEN}[P2P] Sent {length} bytes to {target_ip}:{target_port}{Style.RESET_ALL}")
            return True
        except Exception as e:
            print(f"{Fore.RED}[P2P Send Error] {e}{Style.RESET_ALL}")
            return False

    def stop(self):
        self.running = False
        self.socket.close()
