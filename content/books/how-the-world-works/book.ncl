# Written for refl. Facts come from the sources named in THIRD_PARTY.md;
# the texts are original. Changing a word of a published text moves the
# readers' marks: see `just book-relock`.
{
  id = "book.how-the-world-works",
  title = { en = "How the World Works", ru = "Как устроен мир", uz = "Dunyo qanday tuzilgan" },
  level = "B1",
  license = "original",
  source = "Written for refl",
  chapters = [
    {
      title = { en = "Everything Is Moving", ru = "Всё движется", uz = "Hamma narsa harakatda" },
      file = "1-everything-is-moving.txt",
      questions = [
        { prompt = "What is heat, according to the text?", answer = "The movement of molecules", wrong = ["A material that fire adds to water", "Steam that rises from a pan"] },
        { prompt = "Why does a full bottle of water break in the freezer?", answer = "Ice needs more space than water.", wrong = ["Glass becomes smaller when it is cold.", "The molecules in ice move faster."] },
        { prompt = "What happens to molecules in ice?", answer = "They keep their places but still shake.", wrong = ["They stop moving completely.", "They fly off into the air."] },
        { prompt = "Why does blowing on soup make it cooler?", answer = "The fastest molecules are carried away.", wrong = ["Your breath contains cold water.", "The soup's molecules form a pattern."] },
      ],
    },
    {
      title = { en = "How Old Is the Earth?", ru = "Сколько лет Земле?", uz = "Yerning yoshi nechada?" },
      file = "2-how-old-is-the-earth.txt",
      questions = [
        { prompt = "How can uranium and lead show the age of a rock?", answer = "Uranium turns into lead at a speed that never changes.", wrong = ["Old rocks contain no lead at all.", "Lead becomes heavier every year."] },
        { prompt = "Why did Patterson build a very clean laboratory?", answer = "Lead from the air and dust spoiled his results.", wrong = ["His professor required it for safety.", "Meteorites are dangerous to touch."] },
        { prompt = "Why did he use meteorites?", answer = "They are as old as the Earth and have not changed.", wrong = ["They contain more uranium than other rocks.", "They were easier to find than old rocks."] },
        { prompt = "What did the ice from Greenland show?", answer = "The amount of lead had grown a lot in modern times.", wrong = ["Lead has always been in the air in the same amount.", "The ice was as old as the Earth."] },
      ],
    },
    {
      title = { en = "The Year Without a Summer", ru = "Год без лета", uz = "Yozsiz yil" },
      file = "3-the-year-without-a-summer.txt",
      questions = [
        { prompt = "What was the real cause of the bad weather in 1816?", answer = "A volcano had put gas and dust high into the sky.", wrong = ["Dark spots had appeared on the sun.", "It had rained too much in Switzerland."] },
        { prompt = "How much did the average temperature fall?", answer = "By less than one degree", wrong = ["By several degrees", "By about ten degrees"] },
        { prompt = "Why didn't people in Europe know the cause?", answer = "News was slow, and nobody saw the connection.", wrong = ["The government kept it secret.", "Scientists refused to study the volcano."] },
        { prompt = "How did the weather help Mary Shelley to write her book?", answer = "She had to stay inside, and the group told stories.", wrong = ["She saw a storm that destroyed a town.", "She met a scientist who was studying volcanoes."] },
      ],
    },
    {
      title = { en = "Why We Sleep", ru = "Зачем мы спим", uz = "Nega uxlaymiz" },
      file = "4-why-we-sleep.txt",
      questions = [
        { prompt = "What does the brain do with memories during sleep?", answer = "It makes the important ones stronger.", wrong = ["It keeps everything that happened during the day.", "It switches off and stores nothing."] },
        { prompt = "What does the experiment with two lists show?", answer = "Sleep helps people to remember what they learned.", wrong = ["People learn better in the morning.", "A long list is easier to learn in a group."] },
        { prompt = "What was dangerous about sleeping six hours a night?", answer = "People did not notice how badly they were working.", wrong = ["People became ill after two weeks.", "People could not fall asleep any more."] },
        { prompt = "What advice does the writer give before an exam?", answer = "Study less and sleep the whole night.", wrong = ["Study until late and sleep after the exam.", "Study only in the morning."] },
      ],
    },
    {
      title = { en = "The Stone That Keeps Tigers Away", ru = "Камень, который отпугивает тигров", uz = "Yoʻlbarslarni haydaydigan tosh" },
      file = "5-the-stone-that-keeps-tigers-away.txt",
      questions = [
        { prompt = "What is wrong with the man's argument about the stone?", answer = "He never asks what would happen without the stone.", wrong = ["He is lying about the tigers.", "He has not had the stone long enough."] },
        { prompt = "Why does the writer mention a cold?", answer = "People recover from it anyway, so the medicine may do nothing.", wrong = ["It is an illness that no medicine can treat.", "It is as dangerous as a tiger."] },
        { prompt = "Why must one group receive something that contains nothing?", answer = "To see how fast people recover without the medicine", wrong = ["To save money on the experiment", "To make people believe in the medicine"] },
        { prompt = "What does the writer think of a claim that nothing can prove wrong?", answer = "It tells us nothing.", wrong = ["It must be true.", "It is the strongest kind of claim."] },
      ],
    },
  ],
}
