public class ConEmailPhoneDef {
    Public Static Void CheckPhone(List<contact> CL){
        For(Contact EC:CL){
            if(EC.phone==null){
                EC.phone='99999999999';
            }
            
        }
    }
    
    Public Static Void CheckEmail(List<Contact>CL){
        For(Contact EC:CL){
            if(EC.Email==null){
                EC.Email='no@mail.com';
            }
        }
    }

}