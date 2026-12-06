ShootableProjectileAiMissile = 
{
    "BA_Suzumi",
    "BA_HareA",
    "BA_KEI_BA_Suzumi",
    "BA_KEI_BA_HareA",
    "BA_KEI_missile",
    "BA_KEI_missile2",
    "BA_Mutsuki",
    "BA_Iroha2",
    "BA_Iroha3",
    "BA_Shiroko2",
    "BA_Miyako2",
    "BA_Miyako3",
    "BA_Koharu",
    "BA_Yuzu",
    "BA_YuzuM",
}
for i = 1, #ShootableProjectileAiMissile do 
    ShootableProjectile[ShootableProjectileAiMissile[i]] = true
end