import subprocess
import time
import sys
import threading
from orchestrator import Orchestrator
from colorama import Fore, Style

def start_node(port):
    """Starts a node process."""
    cmd = [sys.executable, "node.py", str(port)]
    # Use Popen to run in background
    return subprocess.Popen(cmd, creationflags=subprocess.CREATE_NEW_CONSOLE)

def main():
    print(f"{Fore.YELLOW}[SYSTEM] Starting Distributed GPU Network...{Style.RESET_ALL}")
    
    # 1. Start Orchestrator
    orch = Orchestrator()
    orch.start()
    
    # 2. Start Nodes (Simulating 2 different machines)
    print(f"{Fore.YELLOW}[SYSTEM] Booting Node A (Port 5001)...{Style.RESET_ALL}")
    node_a_proc = start_node(5001)
    
    print(f"{Fore.YELLOW}[SYSTEM] Booting Node B (Port 5002)...{Style.RESET_ALL}")
    node_b_proc = start_node(5002)
    
    time.sleep(5) # Wait for nodes to initialize
    
    # 3. Register Nodes (Manually for this demo)
    # In real life, nodes would auto-discover orchestrator
    node_a_info = {
        "id": "node_alpha_gpu_01",
        "device": "NVIDIA RTX 3060 (Simulated)",
        "port": 5001
    }
    node_b_info = {
        "id": "node_beta_mobile_01",
        "device": "Snapdragon 8 Gen 2 (Simulated)",
        "port": 5002
    }
    
    orch.register_node(node_a_info)
    orch.register_node(node_b_info)
    
    # 4. Run Job
    print(f"\n{Fore.GREEN}[USER] Requesting: 'A futuristic city with flying cars'{Style.RESET_ALL}")
    time.sleep(1)
    orch.dispatch_job("Futuristic City")
    
    print(f"\n{Fore.YELLOW}[SYSTEM] Simulation Complete. Shutting down...{Style.RESET_ALL}")
    node_a_proc.terminate()
    node_b_proc.terminate()

if __name__ == "__main__":
    main()
