[Is Internet Voting Trustworthy? The Science and the Policy Battles](https://scholars.unh.edu/cgi/viewcontent.cgi?article=1456&context=unh_lr)


Repositories

: [Vote Secure](https://github.com/FreeAndFair/VoteSecure)
: Sequent
: Belenios

"In terms of why this is bad policy, we need to understand the general principle on which New Zealand elections operate. Voting generally is considered to be “A Good Thing” which ought to be made as easy and accessible as possible. So, we continue to provide a huge number of polling places across the country (including in rural areas where only a handful of votes result). We allow people to cast their votes at any polling place anywhere in the country for pretty much any reason (even if this results in their casting a special vote). We do not have any voter ID rules in place, relying instead on after-the-fact roll checks to pick up any double-voting issues. And we always have allowed people to enrol and vote on the same day right up to the day before election day itself (with this approach then extended to election day itself in 2020)."

Andrew Geddis https://thespinoff.co.nz/politics/25-07-2025/changes-to-electoral-law-will-disenfranchise-thousands-and-may-not-save-any-time


Between 1 April, when the campaign started, and 30 June 2025, the percentage of enrolment records with an email address increased from 57.8% to 60.5% and the percentage with a mobile number increased from 77.8% to 79.0%

[Electoral Commission](https://elections.nz/assets/pagecomponent-file-files/Electoral-Commission-annual-report-2024-2025.pdf)

[ChatGPT discussion](https://chatgpt.com/share/6a40a644-1ae4-83ec-9a4b-acacbeba8ccb)

[My list](https://wrmack.github.io/online)

[UK research](https://www.theiet.org/media/9537/internet-voting-in-the-uk.pdf) also https://www.theiet.org/impact-society/policy-and-public-affairs/digital-futures-policy/reports-and-papers/internet-voting-in-the-uk

Discussion of how internet ballot return is different to banking etc: https://isg.berkeley.edu/wp-content/uploads/2022/12/Working-Group-Statement-on-Internet-Ballot-Return.pdf



https://eprint.iacr.org/2026/1437.pdf 

2.2.1 Verifiability
Real-world e-voting systems are subject to manipulation. This could be through active
attemptsbyanadversary,orthroughunintendeddefectsintheinstalledelectionsoftware.
Itisimportanttoprotecttheintegrityofanelection;thevotersshouldbeabletoseethat
theirvoteconsistsoftheirintendedchoiceandnoother,andthefinaloutcomeshouldresult
from the correct tally of all the votes. The notion of verifiability captures the integrity
of an election. Sako and Killian [SK95] initially described the following two variants of
verifiability.
• Individualverifiability:Avoter can verify thattheirvoteisincludedin theelection;
• Universalverifiability:Anyonecancheckthattheelectionoutcomeistheresultof
tallying all thevotes.
A refined notion of verifiability is End to End (E2E) verifiability [SH16]. This involves the
following verification checks.
• Cast as intended: Any voter may verify that their vote truly represents their intended
choiceandnot another;
• Recordedascast:Thevoterisgiveninformation(e.g.,areceipt)toverifythattheir
vote has beenrecordedand included in thetallyingprocess;
• Talliedas recorded: Anyone (includingathird-party observer)may verifythatthe
finaltallyisthe resultofaggregating each recorded vote.
In our taxonomy, we consider individual verifiability to be the composition of “cast as
intended” and “recorded as cast”, as these verification checks must be performed by a voter
themselves. We then consider universal verifiability to encompass “tallied as recorded”, as
this verification check may be performed by any interested party. It is common for e-voting
systemstopublishinformationontoapublicbulletinboardinordertoguaranteeverifiability
andenabletheseverificationcheckstobe possible;thismayincludeashuffleof thevotes
and the full tally for the election[Hu22].
2.2.2 Vote Privacy
Eachvoteshouldonlybeknowntotheindividualwhocastit.Thisisawidelyrecognised
humanrightwhichisdescribedviaArticle21oftheUniversalDeclarationofHumanRights
(UDHR)[UN48].Withoutvoteprivacy,votersaresubjecttointimidation,coercion,andvote
buying. Vote privacy is often described through the following security properties[AM16].
• Ballot secrecy:Avotingsystem must notreveal thevote for a voter;
• Receipt freeness: A voting system should not provide any evidence in the receipt4
that enablesthe voterto prove toa thirdpartyhow they voted;
• Coercion resistance: A voter should be able to vote for their intended choice even
whilst beinginfluenced by acoercer.
Thesethreepropertiesarethemostcommondescriptorsofvoteprivacyintheliterature,
with each property implying the previous one, i.e., coercion resistance implies receipt
freeness,andreceiptfreenessimpliesballotsecrecy[AM16].However,thesatisfactionof
these properties alone may not be sufficient to guarantee the privacy of an individual’s vote,
sinceprivateinformationinavotemayberevealedthroughthepublishedelectionresult
(e.g.,considertheextremecasewheneveryvoterunanimouslychoosesthesamecandidate).
Thisismorelikelyaconcernfore-votingsystemsthatimplementrankedvoting.Inplurality
voting,avotecontainslimitedinformationasitcanonlycounttowardsoneofafewchoices.
However, in ranked voting, each vote is an ordering of all or some of the choices in the
election and hence some votes are much less likely to be cast than others. This presents the
following attack scenario when counts of different rankings are published after the election:
an adversary coerces a voter to list a particular choice as their first preference, with the
remaining choices listed in an obscure ordering chosen by the adversary themselves. At the
endof theelection, thecoercermust simplycheckthatthevotewiththeobscureordering
appears on the p





https://eprint.iacr.org/2021/391.pdf 

Though we only use a single case study in the paper, the recommendations
made in Section 3 are based on the authors’ experiences in examining over a
dozen diﬀerent e-voting schemes, including:
– The iVote system used in the Australian states of New South Wales and
Western Australia.
– The SwissPost system used in Switzerland.
– The CHVote system from Switzerland.
– The Helios system used by the International Association for Cryptologic
Research.
– The Zeus system by GRNET.
– The Verify My Vote by the University of Surrey.
– The EVACS system used in the Australian Capital Territory.
– The STARVote system used in Travis county Texas.
– The UniCrypt system by the Bern University of Applied Sciences.
– The Verificatum Mixnet used in several systems.
– The ElectionGuard library by Microsoft.
– The vVote system used in the Australian state of Victoria.


https://eprint.iacr.org/2025/1625.pdf
A Practical and Fully Distributed E-Voting Protocol for the Swiss Context