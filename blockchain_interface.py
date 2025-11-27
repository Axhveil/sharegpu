import time
import uuid
import random
from colorama import Fore, Style

class BlockchainInterface:
    def __init__(self):
        self.contract_address = "0x742d35Cc6634C0532925a3b844Bc454e4438f44e"
        self.wallet_address = f"0x{uuid.uuid4().hex[:40]}"
        self.balance = 100.0 # Tokens

    def register_node(self, node_id, capabilities):
        """Simulates staking tokens to register a node."""
        print(f"{Fore.YELLOW}[BLOCKCHAIN] Staking 10 Tokens to register Node {node_id[:8]}...{Style.RESET_ALL}")
        time.sleep(0.5) # Simulate block time
        self.balance -= 10
        print(f"{Fore.YELLOW}[BLOCKCHAIN] Transaction Confirmed! Balance: {self.balance}{Style.RESET_ALL}")
        return True

    def record_job(self, job_id, provider_id, compute_units):
        """Records a completed job on-chain."""
        print(f"{Fore.YELLOW}[BLOCKCHAIN] Verifying Proof of Compute for Job {job_id[:8]}...{Style.RESET_ALL}")
        time.sleep(0.2)
        if random.random() > 0.05: # 95% success rate
            reward = compute_units * 0.5
            print(f"{Fore.YELLOW}[BLOCKCHAIN] Proof Valid. Rewarding {provider_id[:8]} with {reward} Tokens.{Style.RESET_ALL}")
            return True
        else:
            print(f"{Fore.RED}[BLOCKCHAIN] Proof Invalid! Slashing stake.{Style.RESET_ALL}")
            return False
