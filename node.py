import onnxruntime as ort
import platform
import json
import uuid
import sys
import time
import numpy as np
from colorama import init, Fore, Style
from p2p_bridge import P2PBridge

# Initialize colorama
init()

class ComputeNode:
    def __init__(self, port=5000):
        self.node_id = str(uuid.uuid4())
        self.port = port
        self.os_info = platform.system() + " " + platform.release()
        self.providers = ort.get_available_providers()
        self.device_name = self._get_device_name()
        self.p2p = P2PBridge(port=self.port)
        
    def _get_device_name(self):
        # Simple heuristic to guess the primary device
        if 'CUDAExecutionProvider' in self.providers:
            return "NVIDIA GPU (CUDA)"
        elif 'ROCMExecutionProvider' in self.providers:
            return "AMD GPU (ROCm)"
        elif 'DmlExecutionProvider' in self.providers:
            return "DirectML GPU (Windows)"
        elif 'CoreMLExecutionProvider' in self.providers:
            return "Apple Neural Engine (CoreML)"
        else:
            return "CPU (Fallback)"

    def report_capabilities(self):
        print(f"{Fore.CYAN}╔════════════════════════════════════════════════════╗{Style.RESET_ALL}")
        print(f"{Fore.CYAN}║         DECENTRALIZED COMPUTE NODE v0.1            ║{Style.RESET_ALL}")
        print(f"{Fore.CYAN}╠════════════════════════════════════════════════════╣{Style.RESET_ALL}")
        print(f"║ {Fore.GREEN}Node ID{Style.RESET_ALL}      : {self.node_id}")
        print(f"║ {Fore.GREEN}Port{Style.RESET_ALL}         : {self.port}")
        print(f"║ {Fore.GREEN}OS System{Style.RESET_ALL}    : {self.os_info}")
        print(f"║ {Fore.GREEN}Primary HW{Style.RESET_ALL}   : {self.device_name}")
        print(f"║ {Fore.GREEN}Drivers{Style.RESET_ALL}      : {', '.join(self.providers)}")
        print(f"{Fore.CYAN}╚════════════════════════════════════════════════════╝{Style.RESET_ALL}")
        
        return {
            "id": self.node_id,
            "port": self.port,
            "os": self.os_info,
            "device": self.device_name,
            "providers": self.providers
        }

    def on_receive_data(self, data, addr):
        """Callback when data arrives via P2P."""
        print(f"\n{Fore.YELLOW}[JOB] Received Data from {addr}!{Style.RESET_ALL}")
        
        # Check if it's a "Job"
        if isinstance(data, dict) and 'type' in data:
            if data['type'] == 'tensor_chunk':
                self.process_chunk(data)
            elif data['type'] == 'ping':
                print(f"Ping received.")

    def process_chunk(self, job_data):
        """Simulates processing a model chunk."""
        print(f"{Fore.MAGENTA}[COMPUTE] Processing Layer {job_data['layer_start']} - {job_data['layer_end']}...{Style.RESET_ALL}")
        
        # Simulate GPU Load
        tensor = job_data['tensor']
        time.sleep(1.5) # Simulate 1.5s inference time
        
        # Modify tensor (Simulate processing)
        output_tensor = tensor + 1 
        
        print(f"{Fore.GREEN}[COMPUTE] Finished!{Style.RESET_ALL}")
        
        # If there is a next hop, send it
        if job_data.get('next_hop'):
            next_ip, next_port = job_data['next_hop']
            print(f"{Fore.BLUE}[NETWORK] Forwarding to next node: {next_ip}:{next_port}{Style.RESET_ALL}")
            
            # Update job data for next node
            new_job = job_data.copy()
            new_job['tensor'] = output_tensor
            new_job['layer_start'] += 10
            new_job['layer_end'] += 10
            new_job['next_hop'] = None # End of line for this demo
            
            self.p2p.send_data(next_ip, next_port, new_job)
        else:
            print(f"{Fore.GREEN}[DONE] Final Result Ready.{Style.RESET_ALL}")

    def start(self):
        print(f"\n{Fore.YELLOW}[*] Initializing Node...{Style.RESET_ALL}")
        self.report_capabilities()
        
        # Start P2P Listener
        self.p2p.start_server(self.on_receive_data)
        
        print(f"\n{Fore.YELLOW}[*] Node Online & Waiting for Tensors...{Style.RESET_ALL}")
        # Keep alive
        try:
            while True:
                time.sleep(1)
        except KeyboardInterrupt:
            print(f"\n{Fore.RED}[!] Node shutting down.{Style.RESET_ALL}")
            self.p2p.stop()

if __name__ == "__main__":
    # Allow port override for testing multiple nodes on one machine
    port = 5000
    if len(sys.argv) > 1:
        port = int(sys.argv[1])
        
    node = ComputeNode(port=port)
    node.start()
