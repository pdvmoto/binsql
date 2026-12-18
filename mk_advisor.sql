
DEFINE ADV_USER=&1

create user &&ADV_USER identified by  "Advisor_123456!";

grant create session        to &&ADV_USER ; 

grant ADVISOR               to &&ADV_USER ; 

grant SELECT ANY TABLE      to &&ADV_USER ; 

grant SELECT ANY DICTIONARY to &&ADV_USER ; 
