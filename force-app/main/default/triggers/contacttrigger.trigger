trigger contacttrigger on contact(before update, after update){
   
    if (trigger.isafter && trigger.isupdate){
        kewlmethod();
    }
    public static void kewlmethod(){
        for(contact con : trigger.new){
           
           
        }
    }
}