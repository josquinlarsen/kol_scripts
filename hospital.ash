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

void main(int adventures) {
    //int advs = get_adventures();
    int advs = adventures;
    int turns = 0;
    
    int mirror_count = 0;

    location hospital = $location[The Hidden Hospital];
    item mirror = $item[head mirror];
    item scrubs = $item[midriff scrubs];
    item stocking = $item[compression stocking];

    int scrubs_start = item_amount(scrubs);
    int stocking_start = item_amount(stocking);
    String cannon = "Cannelloni Cannon";
    String combat_macro = "skill Cannelloni Cannon;";

    while (turns < advs) {
        adv1(hospital, -1, combat_macro);
        turns += 1;
        
        if (have_effect($effect[beaten up]) == 0) {
            int got_mirror = item_amount(mirror);
            if (got_mirror == 1) {
                mirror_count += 1;
                put_closet(mirror, 1);
            }
        }
    }

    print("You received:"); 
    int final_scrubs = item_amount(scrubs) - scrubs_start;
    int final_stocking = item_amount(stocking) - stocking_start;
    print(""+mirror_count+ " mirrors", "blue");
    if (final_scrubs > 0) {
        print("Got "+final_scrubs+ " scrubs", "blue");
    }
    if (final_stocking > 0) {
        print("Got "+final_stocking+ " stockings", "blue");
        print("Selling "+final_stocking+ " stockings", "green");
        autosell(final_stocking, stocking);
    }
 }