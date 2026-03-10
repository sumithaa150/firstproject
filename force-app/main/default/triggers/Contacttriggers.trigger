trigger Contacttriggers on Contact (before insert, before update) {
for (Contact con : Trigger.new) {
        if (String.isBlank(con.Description)) {
            con.Description = 'This contact description is auto updated by  trigger.';
        }
    }
}