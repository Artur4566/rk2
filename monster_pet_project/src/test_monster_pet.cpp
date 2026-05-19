#include <iostream>
#include <cassert>
#include <memory>
#include "monster_pet.h"

// Простой фреймворк для тестов
#define TEST(name) bool name()
#define ASSERT_EQ(expected, actual) \
    do { \
        auto exp = (expected); \
        auto act = (actual); \
        if (exp != act) { \
            std::cerr << "FAIL: " << __FILE__ << ":" << __LINE__ << " - " \
                      << #expected << " (" << exp << ") != " \
                      << #actual << " (" << act << ")" << std::endl; \
            return false; \
        } \
    } while(0)

#define ASSERT_TRUE(condition) \
    do { \
        if (!(condition)) { \
            std::cerr << "FAIL: " << __FILE__ << ":" << __LINE__ << " - " \
                      << #condition << " is false" << std::endl; \
            return false; \
        } \
    } while(0)

TEST(test_static_slime_battle_bonus) {
    PetAdapterStatic<Slime> petSlime;
    ASSERT_EQ(16, petSlime.BattleBonus());  // 6 + 20/2 = 16
    return true;
}

TEST(test_static_slime_cuteness) {
    PetAdapterStatic<Slime> petSlime;
    ASSERT_EQ(8, petSlime.CutenessAbility());  // 20 - 2*6 = 8
    return true;
}

TEST(test_static_goblin_battle_bonus) {
    PetAdapterStatic<Goblin> petGoblin;
    ASSERT_EQ(35, petGoblin.BattleBonus());  // 30 + 10/2 = 35
    return true;
}

TEST(test_static_dragon_battle_bonus) {
    PetAdapterStatic<Dragon> petDragon;
    ASSERT_EQ(1250, petDragon.BattleBonus());  // 1000 + 500/2 = 1250
    return true;
}

TEST(test_dynamic_change_monster) {
    auto slime = std::make_unique<Slime>();
    auto goblin = std::make_unique<Goblin>();
    
    PetAdapterDynamic petAdapter(std::move(slime));
    ASSERT_EQ("Slime", petAdapter.Name());
    
    auto returned = petAdapter.ChangeMonster(std::move(goblin));
    ASSERT_EQ("Goblin", petAdapter.Name());
    ASSERT_TRUE(returned != nullptr);
    ASSERT_EQ("Slime", returned->Name());
    
    return true;
}

TEST(test_dynamic_battle_bonus_after_change) {
    auto slime = std::make_unique<Slime>();
    auto goblin = std::make_unique<Goblin>();
    
    PetAdapterDynamic petAdapter(std::move(slime));
    ASSERT_EQ(16, petAdapter.BattleBonus());  // Slime
    
    petAdapter.ChangeMonster(std::move(goblin));
    ASSERT_EQ(35, petAdapter.BattleBonus());  // Goblin
    
    return true;
}

TEST(test_static_name) {
    PetAdapterStatic<Slime> petSlime;
    ASSERT_EQ("Slime", petSlime.Name());
    
    PetAdapterStatic<Goblin> petGoblin;
    ASSERT_EQ("Goblin", petGoblin.Name());
    
    PetAdapterStatic<Dragon> petDragon;
    ASSERT_EQ("Dragon", petDragon.Name());
    
    return true;
}

TEST(test_dynamic_name) {
    auto slime = std::make_unique<Slime>();
    PetAdapterDynamic petAdapter(std::move(slime));
    ASSERT_EQ("Slime", petAdapter.Name());
    
    return true;
}

int main() {
    std::cout << "Running tests..." << std::endl;
    std::cout << "=================" << std::endl;
    
    bool all_passed = true;
    int passed = 0;
    int total = 0;
    
    #define RUN_TEST(test) \
        do { \
            total++; \
            std::cout << "Running " << #test << "... "; \
            if (test()) { \
                std::cout << "PASSED" << std::endl; \
                passed++; \
            } else { \
                std::cout << "FAILED" << std::endl; \
                all_passed = false; \
            } \
        } while(0)
    
    RUN_TEST(test_static_slime_battle_bonus);
    RUN_TEST(test_static_slime_cuteness);
    RUN_TEST(test_static_goblin_battle_bonus);
    RUN_TEST(test_static_dragon_battle_bonus);
    RUN_TEST(test_static_name);
    RUN_TEST(test_dynamic_name);
    RUN_TEST(test_dynamic_change_monster);
    RUN_TEST(test_dynamic_battle_bonus_after_change);
    
    std::cout << "=================" << std::endl;
    std::cout << "Results: " << passed << "/" << total << " tests passed" << std::endl;
    
    return all_passed ? 0 : 1;
}
