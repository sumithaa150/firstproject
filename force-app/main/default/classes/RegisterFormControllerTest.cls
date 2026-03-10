@IsTest
public class RegisterFormControllerTest {

    @IsTest
    static void testCreateAccount() {

        RegisterFormController.AccountWrapper w =
            new RegisterFormController.AccountWrapper();

        w.firstName = 'Test';
        w.lastName = 'User';
        w.phone = '1234567890';
        w.country = 'India';
        w.rating = 'Hot';

        Test.startTest();
        List<Id> accIds =
            RegisterFormController.createAccounts(
                new List<RegisterFormController.AccountWrapper>{ w }
            );
        Test.stopTest();

        System.assertEquals(1, accIds.size());
        System.assertNotEquals(null, accIds[0]);
    }
}