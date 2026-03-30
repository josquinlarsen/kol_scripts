script "hospital.ash";

// get number of adventures
// set up:
// 
// check skills (Singer's Faithful Ocelot; Only Dogs Love a Drunken Sailor; Fat Leon's Phat Loot Lyric; Leash of Linguini; Empathy; Polka of Plenty; Disco Leer)
//      - >= number of adventures (if not : buff) (if not enough mana, restore mana (nun's or item))
// check familiar == monkey ; if pastamancer thrall = Lasagmbie
// 
// Custom Combat Script (CCS)
// if monster == surgeon && olfact != surgeon: olfact surgeon
// cast Cannelloni Canon
// if item == head mirror : move to closet ; increment counter
// if item == midriff scrubs : increment counter
// if item == compression stocking : increment counter
//
// after adventures : 
//  - take out (x head mirrors), pulverize ; 
//  - pulverize (y midriff scrubs)
//  - autosell (z compression stockings)


string olfact_surgeon(int round, monster opp, string text) {
    int olfactsToUse = 1;
    monster olfactedMonster = get_property("olfactedMonster").to_monster();
    if (olfactedMonster == $monster[pygmy witch surgeon]) {
        return get_ccs_action(round);
    }
    if(opp != $monster[pygmy witch surgeon]) {
        return get_ccs_action(round);
    }
    if(round == 1 && have_skill($skill[Transcendent Olfaction]) && get_property("_olfactionsUsed").to_int() < olfactsToUse) {
        return "skill Transcendent Olfaction";
    }
    return get_ccs_action(round - 1);
}

int get_adventures() {
    int advs = to_int(user_confirm(
        "How many adventures would you like to spend? "
    ));
    if (advs < my_adventures() || my_adventures() == 0) abort("You don't have enough adventures.");
    if (advs <= 0) {
        print("No adventures requested", "red");
    }
    return advs;
}

void main() {
    int advs = get_adventures();
    int turns = 0;
    int mirror_count = 0;
    int scrubs_count = 0;
    int stocking_count = 0;
    location hospital = $location[The Hidden Hospital];
    item mirror = $item[head mirror];
    item scrubs = $item[midriff scrubs];
    item stocking = $item[compression stockings];

    macro combat_macro;
    combat_macro.add("skill Cannelloni Canon");

    while (turns < advs) {
        adv1(hospital, "olfact_surgeon", combat_macro);
        turns += 1;
        
        if (have_effect($effect[beaten_up]) == 0) {
            results = extract_items( last_message() );
            print("You acquired the following items:", "green");
            foreach it, number in results:
                print(""+number+", "+it, "blue:);
                if (it == mirror) {mirror_count += 1;}
                closet_put(mirror, 1);
                if (it == scrubs) {scrubs_count += 1;}
                if (it == stocking) {stocking_count += 1;}
        }
    }

    print("You received:"); 
    print(""+mirror_count+ " mirrors, "blue");
    print(""+scrubs_count+ " scrubs", "blue");
    print(""+stocking_count+ " stockings", "blue");
    
    if (stocking_count > 0) {
        print("Selling "+stocking_count+ " stockings");
        autosell(stocking_count, stockings)
    }
    if (scrubs_count > 0) {
        print("Pulverizing " +scrubs_count+ "scrubs", "blue");
        pulverize(scrubs_count, scrubs);
    }
 }