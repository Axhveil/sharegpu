// Simple wallet management for the frontend
// Uses ethers.js (assumed to be loaded via CDN)

const WalletManager = {
    getWallet: function () {
        const privateKey = localStorage.getItem('gpu_sharing_wallet');
        if (privateKey) {
            return new ethers.Wallet(privateKey);
        }
        return null;
    },

    createWallet: function () {
        const wallet = ethers.Wallet.createRandom();
        localStorage.setItem('gpu_sharing_wallet', wallet.privateKey);
        return wallet;
    },

    getAddress: function () {
        const wallet = this.getWallet();
        return wallet ? wallet.address : null;
    },

    hasWallet: function () {
        return !!localStorage.getItem('gpu_sharing_wallet');
    },

    logout: function () {
        localStorage.removeItem('gpu_sharing_wallet');
    }
};
