var account = "0x71562b71999873db5b286df957af199ec94617f7";
var password = "terimummymerifan";

try {
    var unlocked = personal.unlockAccount(account, password, 1);
    if (unlocked) {
        console.log("VERIFICATION_RESULT: SUCCESS");
    } else {
        console.log("VERIFICATION_RESULT: FAILURE");
    }
} catch (e) {
    console.log("VERIFICATION_RESULT: ERROR " + e);
}
