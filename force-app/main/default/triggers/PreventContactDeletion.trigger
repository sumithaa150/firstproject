trigger PreventContactDeletion on Contact (before delete) {
for (Contact con : Trigger.old) {
        if (con.AccountId == null) {
            con.addError('The contact cannot be deleted because it is not linked to an Account.');
        }
    }
}