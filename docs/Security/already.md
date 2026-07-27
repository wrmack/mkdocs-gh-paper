
# Parliamentary elections already do it

## Overseas voters

Overseas voters have been able to vote using the internet since 2002. The regulations provide for issuing and returning voting documents electronically.  The regulation for issuing special voting documents to overseas electors was added in 2002 ([regulation 45A](https://legislation.govt.nz/regulation/public/1996/0093/1.0/DLM210521.html)). The regulation providing overseas voters to also return special voting documents electronically was added in 2014 ([regulation 47B](https://legislation.govt.nz/regulation/public/1996/0093/46.0/DLM5897514.html)).  

## Issuing and returning voting documents electronically

The process for voting is described on [vote.nz](https://www.vote.nz/voting/how-to-vote/vote-from-overseas/).  There is a video which shows the voter connecting to vote.nz, downloading the voting document, printing a hard copy, using the hard copy to vote and sign the declaration, scanning it, then uploading it to vote.nz.  With an iPad, or other touch screen technology, it is not necessary to print a hard copy. This use of the internet might be described as the electronic transfer of voting documents over the internet - rather than as online voting.

## Online voting

"Online voting" usually refers to voting which is "online". It: 

- uses the internet 
- involves some form of custom voting application.

But a major concern people have about online voting is the risk of being attached to the internet. 

The transfer of documents uses the internet adn the ability for overseas voters to return documents electronically has been in place for some time.

What is the difference between "issuing and returning voting documents electronically" and "online voting" in terms of security? Can the electronic transfer of voting documents be interfered with?

## How are they different in terms of security?

The secure use of the internet for either transferring documents or for online voting means:

- a vote is cast and recorded as intended by the voter
- a vote is counted as cast.

An additional objective, though not a necessary one, is that the casting and counting of a vote is verifiable.

A breach of security occurs if a vote is cast differently to the voter's intention. This has been observed in the United States where machines are used in polling stations - without being connected to the internet. There have been reports of machines flipping a vote from one candidate to another. This is not necessarily a malicious act. In New Zealand local government elections, voting documents are scanned by optical scanners which record the voter's vote. However, to ensure that the machines get it right, staff visually check each scanned voting document. Machines are not perfect.[^1]

Once a voting document has been printed off, completed by the voter and scanned, the representation of the vote is now an image (CHECK). Interfering with an image in order to change a person's vote is more difficult than interfering with an online voting application (for example, if a malicious application listens to key strokes and changes them). The voter connects to the Electoral Commission's website to upload the scanned voting document. The voter may recieve a notification that the upload was successful. However the voter has no way of knowing whether the scanned image was corrupted in some way. If it was corrupted it will not be counted. The Electoral Commission has no way of contacting the voter to let them know that their vote was not counted since all voting is secret. The transmission from the voter's computer device to the website is encrypted and there is a low risk of interference during the actual transmission.

On online voting application which meets the standards for end-to-end verifiability might seem more secure than the electronic transfer of voting documents. It should be more secure, but there have been  instances where researchers have found vulnerabilities in an online voting application's code. [REFERENCES]

All web servers are subject to a class of attack called a "denial of service" attack. This is where a malicious actor sends a large number of requests to the server in order to overwhelm it and prevent it from responding to legitimate requests. In the case of the electronic transfer of voting documents, this could prevent voters from uploading their scanned voting documents. In the case of online voting, a denial of service attack on the server used by the New South Wales Electoral Commission resulted the Supreme Couft ordering a re-run of the 2023 New South Wales state election. [REFERENCE]

An online voting application can count votes without discovering the identity of the voter and verify that the voter's vote was counted. This verifiability is an additional security feature for online voting.

[^1]: For examples of election machines being misconfigured see [Improving the Security of United States Elections with Robust Optimization](https://pubsonline.informs.org/doi/full/10.1287/opre.2023.0422) by Braden L. Crimmins, J. Alex Halderman and Bradley Sturt. 