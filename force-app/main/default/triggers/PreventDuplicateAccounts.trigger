trigger PreventDuplicateAccounts on Account (before insert) {
    Set<String> incomingNames = new Set<String>();
    for (Account acc : Trigger.new) {
        if (!String.isBlank(acc.Name)) {
            incomingNames.add(acc.Name.trim());
        }
    }

    Map<String, Account> existingAccountsMap = new Map<String, Account>();
    for (Account acc : [SELECT Name FROM Account WHERE Name IN :incomingNames]) {
        existingAccountsMap.put(acc.Name.trim(), acc);
    }

    for (Account acc : Trigger.new) {
        String name = acc.Name != null ? acc.Name.trim() : null;
        if (name != null && existingAccountsMap.containsKey(name)) {
            acc.addError('An Account with this name already exists: ' + name);
        }
    }
}