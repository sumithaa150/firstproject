@isTest
public class ContactTestClass {
    
    //Test Case 1- When Phone is Null
   @istest
    Private Static Void Case1(){
        Contact Con= new Contact();
        Con.LastName='test Name';
        Con.Email='Xyz@mail.com';
        Insert Con;
        
        Con=[Select Phone from Contact where Id =: Con.Id];
        System.AssertEquals('99999999999', Con.Phone);
    }
    //Test Case 2- When Phone is Not Null
      @istest
      Private Static Void Case2(){
        Contact Con= new Contact();
        Con.LastName='test Name';
        Con.Email='Xyz@mail.com';
         Con.Phone='1234567890';
        Insert Con;
        
        Con=[Select Phone from Contact where Id =: Con.Id];
        System.AssertEquals('1234567890', Con.Phone);
    }
    //Test Case 3- When Email is Null
       
      @istest
      Private Static Void Case3(){
        Contact Con= new Contact();
        Con.LastName='test Name';
        Con.Phone='1234567890';
        Insert Con;
        
        Con=[Select Email from Contact where Id =: Con.Id];
        System.AssertEquals('no@mail.com', Con.Email);
    }
    //Test Case 4- When Email is Not Null
        @istest
      Private Static Void Case4(){
        Contact Con= new Contact();
        Con.LastName='test Name';
        Con.Phone='1234567890';
        Con.Email='abc@gmail.com';
        Insert Con;
        
        Con=[Select Email from Contact where Id =: Con.Id];
        System.AssertEquals('no@mail.com', Con.Email);
    }
    //Test Case 5- When Phone and Email is Null
    //Test Case 6- When Phone and Email is Not Null
}