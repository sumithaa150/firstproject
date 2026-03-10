trigger demotrigger on Contact (before update,after update ) {
    if(trigger.isbefore && trigger.isupdate){
      system.debug('the trigger executes'); 
    }
    if(trigger.isafter)
    {
        logexecution();
    }
    public static void logexecution(){
        for(contact con:trigger.new){
            system.debug(con);
        system.debug(' the method execution');
    }
}
}