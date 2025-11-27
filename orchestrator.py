import time
import json
import uuid
import numpy as np
from colorama import init, Fore, Style
from p2p_bridge import P2PBridge
from blockchain_interface import BlockchainInterface

init()

class Orchestrator:
    def __init__(self):
        self.nodes = []
        self.blockchain = BlockchainInterface()
        self.p2p = P2PBridge(port=6000) # Orchestrator on port 6000
        
    def register_node(self, node_info):
        # Simulate on-chain registration
        if self.blockchain.register_node(node_info['id'], node_info):
            self.nodes.append(node_info)
            print(f"{Fore.GREEN}[+] Node Registered:{Style.RESET_ALL} {node_info['id']} ({node_info['device']}) @ {node_info['port']}")

    def dispatch_job(self, prompt):
        print(f"\n{Fore.MAGENTA}╔════════════════════════════════════════════════════╗{Style.RESET_ALL}")
        print(f"{Fore.MAGENTA}║             NEW JOB: {prompt:<20}          ║{Style.RESET_ALL}")
        print(f"{Fore.MAGENTA}╚════════════════════════════════════════════════════╝{Style.RESET_ALL}")
        
        if len(self.nodes) < 2:
            print(f"{Fore.RED}[!] Not enough nodes to split job! Need at least 2.{Style.RESET_ALL}")
            return

        # Simple Split Strategy: Node 0 -> Node 1
        node_a = self.nodes[0]
        node_b = self.nodes[1]
        
        print(f"{Fore.CYAN}[SCHEDULER] Splitting Model:{Style.RESET_ALL}")
        print(f"  ➜ Stage 1: {node_a['device']} (Port {node_a['port']})")
        print(f"  ➜ Stage 2: {node_b['device']} (Port {node_b['port']})")
        
        # Create Initial Tensor (Random Noise for Diffusion)
        initial_tensor = np.random.rand(64, 64).astype(np.float32)
        
        job_payload = {
            'type': 'tensor_chunk',
            'job_id': str(uuid.uuid4()),
            'tensor': initial_tensor,
            'layer_start': 0,
            'layer_end': 10,
            'next_hop': ('127.0.0.1', node_b['port']) # Tell Node A to send to Node B
        }
        
        # Send to Node A
        print(f"{Fore.BLUE}[NETWORK] Dispatching to Entry Node ({node_a['port']})...{Style.RESET_ALL}")
        self.p2p.send_data('127.0.0.1', node_a['port'], job_payload)
        
        # Simulate completion tracking
        time.sleep(5)
        self.blockchain.record_job(job_payload['job_id'], node_a['id'], 10)
        self.blockchain.record_job(job_payload['job_id'], node_b['id'], 10)

    def start(self):
        print(f"{Fore.MAGENTA}[*] Orchestrator Online on Port 6000{Style.RESET_ALL}")
        # In a real app, this would listen for user requests via API
        # Here we just wait for the simulation script to drive it

