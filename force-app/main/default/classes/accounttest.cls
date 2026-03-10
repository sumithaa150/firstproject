@istest
public class accounttest {
    @istest
    static void testnewaccountclass(){ // arrange act asset
        account acct = new account( name = 'test account');
        insert acct;
        list<contact> contacts =[select id, firstname, lastname from contact
                         where firstname ='hello' and 
                         lastname ='world' and
                         account.id =:acct.id
                         ];
        system.assert(contacts.size()==1);
        //assert.isfalse( contacts.size() !=1);
        //assert.istrue(contacts.size()==1);
        //assert.areequal(1,contacts.size());
        //assert.arenotqual(0,contacts.size());
        //assert.isnull(contacts);
        //assert.isnotnull(contacts);
        
        }
}