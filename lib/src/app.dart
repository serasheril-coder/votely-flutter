import 'package:flutter/material.dart';

import 'data/demo_data.dart';
import 'data/votely_repository.dart';
import 'models.dart';

const ink = Color(0xFF211A33);
const purple = Color(0xFF7255D9);
const lilac = Color(0xFFF3F0FC);

class VotelyApp extends StatelessWidget {
  const VotelyApp({super.key, required this.repository});
  final VotelyRepository repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VOTELY',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
                seedColor: purple, surface: const Color(0xFFFCFBFE)),
            scaffoldBackgroundColor: const Color(0xFFFCFBFE),
            useMaterial3: true,
            fontFamily: 'Roboto',
            appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFFCFBFE),
                foregroundColor: ink,
                elevation: 0)),
        home: WelcomeScreen(repository: repository),
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.repository});
  final VotelyRepository repository;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(26, 25, 26, 24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Brand(),
                      const Spacer(),
                      Container(
                          width: 176,
                          height: 176,
                          decoration: BoxDecoration(
                              color: lilac,
                              borderRadius: BorderRadius.circular(56)),
                          child: const Center(
                              child: Icon(Icons.how_to_vote_rounded,
                                  size: 92, color: purple))),
                      const SizedBox(height: 34),
                      const Text('Your voice\nshapes tomorrow.',
                          style: TextStyle(
                              fontSize: 38,
                              height: 1.12,
                              fontWeight: FontWeight.w800,
                              color: ink,
                              letterSpacing: -1.2)),
                      const SizedBox(height: 14),
                      const Text(
                          'A thoughtful, transparent way to take part in the decisions that shape your campus.',
                          style: TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: Color(0xFF716B7B))),
                      const Spacer(),
                      PrimaryButton(
                          label: 'Get started',
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) =>
                                      RegisterScreen(repository: repository)))),
                      const SizedBox(height: 12),
                      Center(
                          child: TextButton(
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                      builder: (_) =>
                                          LoginScreen(repository: repository))),
                              child: const Text('I already have an account',
                                  style: TextStyle(
                                      color: purple,
                                      fontWeight: FontWeight.w700)))),
                      const SizedBox(height: 4),
                      const Center(
                          child: Text(
                              'Your choice is yours. Your vote is private.',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF928D9B)))),
                    ]))),
      );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => const Row(children: [
        Icon(Icons.how_to_vote_rounded, color: purple, size: 28),
        SizedBox(width: 8),
        Text('VOTELY',
            style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                color: ink))
      ]);
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
      {super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton.icon(
          onPressed: onPressed,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon),
          label: Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          style: FilledButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)))));
}

class AuthScreen extends StatefulWidget {
  const AuthScreen(
      {super.key, required this.repository, required this.registering});
  final VotelyRepository repository;
  final bool registering;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidePassword = true;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (widget.registering) {
        await widget.repository
            .register(_name.text, _email.text, _password.text);
      } else {
        await widget.repository.signIn(_email.text, _password.text);
      }
      if (!mounted) return;
      final name = await widget.repository.currentName();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute<void>(
              builder: (_) => HomeShell(
                  repository: widget.repository,
                  displayName: name ?? _name.text)),
          (_) => false);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final registering = widget.registering;
    return Scaffold(
        appBar: AppBar(),
        body: SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
                child: Form(
                    key: _formKey,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Brand(),
                          const SizedBox(height: 38),
                          Text(
                              registering
                                  ? 'Join the conversation.'
                                  : 'Welcome back.',
                              style: const TextStyle(
                                  fontSize: 31,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  color: ink)),
                          const SizedBox(height: 9),
                          Text(
                              registering
                                  ? 'Create an account to make your voice count.'
                                  : 'Sign in to continue to your campus ballot.',
                              style: const TextStyle(
                                  color: Color(0xFF716B7B), fontSize: 15)),
                          const SizedBox(height: 30),
                          if (registering) ...[
                            _label('Your name'),
                            _input(
                                _name, 'e.g. Alex Morgan', Icons.person_outline,
                                validator: (v) =>
                                    (v == null || v.trim().length < 2)
                                        ? 'Enter your name'
                                        : null),
                            const SizedBox(height: 16)
                          ],
                          _label('Email address'),
                          _input(
                              _email, 'you@university.edu', Icons.mail_outline,
                              keyboard: TextInputType.emailAddress,
                              validator: (v) => (v == null || !v.contains('@'))
                                  ? 'Enter a valid email address'
                                  : null),
                          const SizedBox(height: 16),
                          _label('Password'),
                          TextFormField(
                              controller: _password,
                              obscureText: _hidePassword,
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'Use at least 6 characters'
                                  : null,
                              decoration: _decoration('At least 6 characters',
                                      Icons.lock_outline)
                                  .copyWith(
                                      suffixIcon: IconButton(
                                          onPressed: () => setState(() =>
                                              _hidePassword = !_hidePassword),
                                          icon: Icon(_hidePassword
                                              ? Icons.visibility_outlined
                                              : Icons
                                                  .visibility_off_outlined)))),
                          const SizedBox(height: 26),
                          PrimaryButton(
                              label:
                                  registering ? 'Create my account' : 'Sign in',
                              onPressed: _busy ? null : _submit,
                              icon: registering
                                  ? Icons.arrow_forward_rounded
                                  : Icons.login_rounded),
                          if (_busy)
                            const Padding(
                                padding: EdgeInsets.only(top: 14),
                                child:
                                    Center(child: CircularProgressIndicator())),
                          const SizedBox(height: 16),
                          Center(
                              child: TextButton(
                                  onPressed: () => Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute<void>(
                                          builder: (_) => registering
                                              ? LoginScreen(
                                                  repository: widget.repository)
                                              : RegisterScreen(
                                                  repository:
                                                      widget.repository))),
                                  child: Text(
                                      registering
                                          ? 'Already registered? Sign in'
                                          : 'New to VOTELY? Create an account',
                                      style: const TextStyle(
                                          color: purple,
                                          fontWeight: FontWeight.w700)))),
                        ])))));
  }

  Widget _label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.w700, color: ink, fontSize: 13)));
  Widget _input(TextEditingController controller, String hint, IconData icon,
          {TextInputType? keyboard, String? Function(String?)? validator}) =>
      TextFormField(
          controller: controller,
          keyboardType: keyboard,
          validator: validator,
          decoration: _decoration(hint, icon));
  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF938DA0)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8E5EE))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8E5EE))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: purple, width: 1.5)));
}

class RegisterScreen extends AuthScreen {
  const RegisterScreen({super.key, required super.repository})
      : super(registering: true);
}

class LoginScreen extends AuthScreen {
  const LoginScreen({super.key, required super.repository})
      : super(registering: false);
}

class HomeShell extends StatefulWidget {
  const HomeShell(
      {super.key, required this.repository, required this.displayName});
  final VotelyRepository repository;
  final String displayName;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late Future<Election> _election;
  @override
  void initState() {
    super.initState();
    _election = widget.repository.loadElection();
  }

  void _refresh() =>
      setState(() => _election = widget.repository.loadElection());
  @override
  Widget build(BuildContext context) => FutureBuilder<Election>(
      future: _election,
      builder: (context, snapshot) {
        final election = snapshot.data ?? sampleElection;
        final pages = <Widget>[
          DashboardPage(
              name: widget.displayName,
              election: election,
              onNavigate: (i) => setState(() => _index = i),
              onSignOut: () async {
                await widget.repository.signOut();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) =>
                              WelcomeScreen(repository: widget.repository)),
                      (_) => false);
                }
              }),
          CandidatesPage(election: election),
          VotePage(
              election: election,
              repository: widget.repository,
              onVoted: _refresh),
          ResultsPage(election: election),
          CandidateMatchPage(election: election),
        ];
        return Scaffold(
            body: SafeArea(child: IndexedStack(index: _index, children: pages)),
            bottomNavigationBar: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                destinations: const [
                  NavigationDestination(
                      icon: Icon(Icons.grid_view_rounded), label: 'Home'),
                  NavigationDestination(
                      icon: Icon(Icons.groups_outlined), label: 'Candidates'),
                  NavigationDestination(
                      icon: Icon(Icons.how_to_vote_outlined), label: 'Vote'),
                  NavigationDestination(
                      icon: Icon(Icons.bar_chart_rounded), label: 'Results'),
                  NavigationDestination(
                      icon: Icon(Icons.auto_awesome_outlined), label: 'Match')
                ]));
      });
}

class DashboardPage extends StatelessWidget {
  const DashboardPage(
      {super.key,
      required this.name,
      required this.election,
      required this.onNavigate,
      required this.onSignOut});
  final String name;
  final Election election;
  final ValueChanged<int> onNavigate;
  final VoidCallback onSignOut;
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
      children: [
        Row(children: [
          const Brand(),
          const Spacer(),
          IconButton(
              onPressed: onSignOut,
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout_rounded, color: ink))
        ]),
        const SizedBox(height: 26),
        Text('Hello, ${name.split(' ').first} 👋',
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 5),
        const Text('Your campus. Your say.',
            style: TextStyle(color: Color(0xFF716B7B), fontSize: 15)),
        const SizedBox(height: 22),
        _ElectionBanner(election: election, onNavigate: onNavigate),
        const SizedBox(height: 26),
        const SectionTitle('Make an informed choice',
            subtitle: 'A little research goes a long way.'),
        const SizedBox(height: 13),
        ActionTile(
            icon: Icons.groups_rounded,
            color: const Color(0xFF328A83),
            title: 'Meet the candidates',
            subtitle: 'Compare ideas and priorities',
            onTap: () => onNavigate(1)),
        const SizedBox(height: 10),
        ActionTile(
            icon: Icons.auto_awesome_rounded,
            color: const Color(0xFFE28A53),
            title: 'Find your Candidate Match',
            subtitle: 'Three questions, one helpful guide',
            onTap: () => onNavigate(4)),
        const SizedBox(height: 10),
        ActionTile(
            icon: Icons.insights_rounded,
            color: purple,
            title: 'Election results',
            subtitle: '${election.totalVotes} community votes counted',
            onTap: () => onNavigate(3)),
        const SizedBox(height: 20),
        const Center(
            child: Text('One person. One vote. A stronger community.',
                style: TextStyle(color: Color(0xFF918B9B), fontSize: 12))),
      ],
    );
  }
}

class _ElectionBanner extends StatelessWidget {
  const _ElectionBanner({required this.election, required this.onNavigate});
  final Election election;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: purple,
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
              colors: [Color(0xFF8066E5), Color(0xFF6042C8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(20)),
              child: const Text('●  LIVE ELECTION',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1))),
          const SizedBox(height: 17),
          Text(election.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22)),
          const SizedBox(height: 6),
          Text(election.organization,
              style: TextStyle(color: Colors.white.withValues(alpha: .82))),
          const SizedBox(height: 16),
          Row(children: [
            const Icon(Icons.schedule_rounded, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text('Closes ${_date(election.closesAt)}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('${election.candidates.length} candidates',
                style: const TextStyle(color: Colors.white70, fontSize: 12))
          ]),
          const SizedBox(height: 16),
          SizedBox(
              width: double.infinity,
              height: 47,
              child: FilledButton(
                  onPressed: () => onNavigate(2),
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: purple,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  child: Text(
                      election.hasVoted
                          ? 'View your ballot'
                          : 'Explore the ballot',
                      style: const TextStyle(fontWeight: FontWeight.w800)))),
        ]),
      );
}

String _date(DateTime date) =>
    '${_month(date.month)} ${date.day}, ${date.year}';
String _month(int month) => const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ][month - 1];

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                color: ink, fontSize: 19, fontWeight: FontWeight.w800)),
        if (subtitle != null)
          Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(subtitle!,
                  style:
                      const TextStyle(color: Color(0xFF817B8A), fontSize: 13)))
      ]);
}

class ActionTile extends StatelessWidget {
  const ActionTile(
      {super.key,
      required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.onTap});
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFECE9F1)),
                  borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                        color: color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(icon, color: color)),
                const SizedBox(width: 13),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, color: ink)),
                      const SizedBox(height: 3),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF817B8A)))
                    ])),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFFAAA5B3))
              ]))));
}

class CandidatesPage extends StatelessWidget {
  const CandidatesPage({super.key, required this.election});
  final Election election;
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(22, 22, 22, 24), children: [
        const SectionTitle('Meet your candidates',
            subtitle: 'Explore each platform before you decide.'),
        const SizedBox(height: 6),
        Text(election.title, style: const TextStyle(color: Color(0xFF817B8A))),
        const SizedBox(height: 18),
        for (final candidate in election.candidates)
          Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: CandidateCard(candidate: candidate))
      ]);
}

class CandidateCard extends StatelessWidget {
  const CandidateCard({super.key, required this.candidate, this.matchPercent});
  final Candidate candidate;
  final int? matchPercent;
  @override
  Widget build(BuildContext context) {
    final color = Color(candidate.color);
    return Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFECE9F1)),
            borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
                radius: 25,
                backgroundColor: color.withValues(alpha: .12),
                child: Text(
                    candidate.name.split(' ').map((e) => e[0]).take(2).join(),
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.w800))),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(candidate.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ink,
                          fontSize: 16)),
                  Text(candidate.role,
                      style: const TextStyle(
                          color: Color(0xFF817B8A), fontSize: 12))
                ])),
            if (matchPercent != null)
              Text('$matchPercent% match',
                  style: const TextStyle(
                      color: purple, fontWeight: FontWeight.w800, fontSize: 12))
          ]),
          const SizedBox(height: 12),
          Text('“${candidate.tagline}”',
              style: const TextStyle(
                  color: Color(0xFF5F5969), fontStyle: FontStyle.italic)),
          const SizedBox(height: 14),
          for (final issue in issueLabels.entries)
            Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Expanded(
                      child: Text(issue.value,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF716B7B)))),
                  Text('${candidate.positions[issue.key] ?? 3}/5',
                      style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF817B8A),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 9),
                  SizedBox(
                      width: 68,
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: LinearProgressIndicator(
                              value: (candidate.positions[issue.key] ?? 3) / 5,
                              minHeight: 6,
                              backgroundColor: const Color(0xFFEDEAF2),
                              color: color)))
                ]))
        ]));
  }
}

class VotePage extends StatefulWidget {
  const VotePage(
      {super.key,
      required this.election,
      required this.repository,
      required this.onVoted});
  final Election election;
  final VotelyRepository repository;
  final VoidCallback onVoted;
  @override
  State<VotePage> createState() => _VotePageState();
}

class _VotePageState extends State<VotePage> {
  String? _selected;
  bool _busy = false;
  Future<void> _cast() async {
    if (_selected == null) return;
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Review your choice'),
                content: const Text(
                    'Your vote is final once submitted. Are you sure you want to cast it for this candidate?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Go back')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Cast vote'))
                ]));
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.repository.castVote(widget.election.id, _selected!);
      if (!mounted) return;
      widget.onVoted();
      showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
                  icon: const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF328A83), size: 48),
                  title: const Text('Your vote is in!'),
                  content: const Text(
                      'Thanks for taking part. Your ballot has been recorded securely.'),
                  actions: [
                    FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Done'))
                  ]));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(error.toString().replaceFirst('Bad state: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(22, 22, 22, 24), children: [
        const SectionTitle('Cast your vote',
            subtitle: 'Take a moment to make your choice.'),
        const SizedBox(height: 20),
        Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
                color: lilac, borderRadius: BorderRadius.circular(18)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.election.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: ink, fontSize: 17)),
              const SizedBox(height: 4),
              Text(widget.election.organization,
                  style: const TextStyle(color: Color(0xFF716B7B))),
              const SizedBox(height: 9),
              Text(widget.election.description,
                  style:
                      const TextStyle(color: Color(0xFF716B7B), fontSize: 13))
            ])),
        const SizedBox(height: 22),
        const Text('Select one candidate',
            style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 12),
        if (widget.election.hasVoted)
          const InfoPanel(
              icon: Icons.verified_rounded,
              title: 'Ballot recorded',
              message:
                  'Your vote has been counted. Every person gets one vote per election.')
        else ...[
          RadioGroup<String>(
              groupValue: _selected,
              onChanged: (value) => setState(() => _selected = value),
              child: Column(children: [
                for (final candidate in widget.election.candidates)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                          onTap: () => setState(() => _selected = candidate.id),
                          borderRadius: BorderRadius.circular(17),
                          child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                  color: _selected == candidate.id
                                      ? lilac
                                      : Colors.white,
                                  border: Border.all(
                                      color: _selected == candidate.id
                                          ? purple
                                          : const Color(0xFFECE9F1),
                                      width:
                                          _selected == candidate.id ? 1.5 : 1),
                                  borderRadius: BorderRadius.circular(17)),
                              child: Row(children: [
                                Radio<String>(
                                    value: candidate.id, activeColor: purple),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(candidate.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: ink)),
                                      Text(candidate.tagline,
                                          style: const TextStyle(
                                              color: Color(0xFF817B8A),
                                              fontSize: 12))
                                    ]))
                              ])))),
              ])),
          const SizedBox(height: 10),
          PrimaryButton(
              label: _busy ? 'Recording your ballot…' : 'Review & cast vote',
              icon: Icons.how_to_vote_rounded,
              onPressed: _busy || _selected == null ? null : _cast),
          const SizedBox(height: 12),
          const Center(
              child: Text('Candidate Match never votes on your behalf.',
                  style: TextStyle(color: Color(0xFF817B8A), fontSize: 12))),
        ]
      ]);
}

class InfoPanel extends StatelessWidget {
  const InfoPanel(
      {super.key,
      required this.icon,
      required this.title,
      required this.message});
  final IconData icon;
  final String title, message;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(18),
      decoration:
          BoxDecoration(color: lilac, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        Icon(icon, color: purple, size: 28),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 4),
          Text(message,
              style: const TextStyle(color: Color(0xFF716B7B), fontSize: 13))
        ]))
      ]));
}

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key, required this.election});
  final Election election;
  @override
  Widget build(BuildContext context) {
    final total = election.totalVotes;
    final ranked = [...election.candidates]
      ..sort((a, b) => b.votes.compareTo(a.votes));
    return ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
        children: [
          const SectionTitle('Election results',
              subtitle: 'A clear view of the community vote.'),
          const SizedBox(height: 20),
          Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: lilac, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                const Icon(Icons.how_to_vote_rounded, color: purple, size: 32),
                const SizedBox(width: 13),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('$total votes counted',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: ink,
                              fontSize: 17)),
                      Text(election.title,
                          style: const TextStyle(
                              color: Color(0xFF817B8A), fontSize: 12))
                    ]))
              ])),
          const SizedBox(height: 20),
          if (total == 0)
            const InfoPanel(
                icon: Icons.hourglass_empty_rounded,
                title: 'Results are on their way',
                message: 'There are no recorded votes yet.')
          else
            for (var i = 0; i < ranked.length; i++)
              Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ResultCard(
                      candidate: ranked[i], rank: i + 1, total: total)),
          const SizedBox(height: 8),
          const Text(
              'Results reflect recorded ballots and may update while voting is open.',
              style: TextStyle(fontSize: 12, color: Color(0xFF817B8A)))
        ]);
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(
      {required this.candidate, required this.rank, required this.total});
  final Candidate candidate;
  final int rank, total;
  @override
  Widget build(BuildContext context) {
    final color = Color(candidate.color);
    final percent = total == 0 ? 0.0 : candidate.votes / total;
    return Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFECE9F1)),
            borderRadius: BorderRadius.circular(19)),
        child: Column(children: [
          Row(children: [
            CircleAvatar(
                backgroundColor: color.withValues(alpha: .12),
                child: Text('$rank',
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.w800))),
            const SizedBox(width: 11),
            Expanded(
                child: Text(candidate.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: ink))),
            Text('${(percent * 100).round()}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w900))
          ]),
          const SizedBox(height: 14),
          ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                  value: percent,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFEDEAF2),
                  color: color)),
          const SizedBox(height: 8),
          Align(
              alignment: Alignment.centerRight,
              child: Text('${candidate.votes} votes',
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF817B8A))))
        ]));
  }
}

class CandidateMatchPage extends StatefulWidget {
  const CandidateMatchPage({super.key, required this.election});
  final Election election;
  @override
  State<CandidateMatchPage> createState() => _CandidateMatchPageState();
}

class _CandidateMatchPageState extends State<CandidateMatchPage> {
  final Map<String, int> _answers = {
    'campus': 3,
    'wellbeing': 3,
    'sustainability': 3
  };
  bool _showResult = false;
  @override
  Widget build(BuildContext context) {
    final ranked = [...widget.election.candidates]
      ..sort((a, b) => _score(b).compareTo(_score(a)));
    return ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
        children: [
          Row(children: [
            const Expanded(
                child: SectionTitle('Candidate Match',
                    subtitle:
                        'Discover whose priorities feel closest to yours.')),
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: lilac, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.auto_awesome_rounded, color: purple))
          ]),
          const SizedBox(height: 10),
          const Text('How important are these issues to you?',
              style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          const Text(
              'Your answers stay on this device. Candidate Match is a guide, not a voting recommendation.',
              style: TextStyle(
                  color: Color(0xFF817B8A), fontSize: 12, height: 1.4)),
          const SizedBox(height: 16),
          for (final issue in issueLabels.entries)
            _IssueQuestion(
                label: issue.value,
                value: _answers[issue.key]!,
                onChanged: (v) => setState(() {
                      _answers[issue.key] = v;
                      _showResult = false;
                    })),
          const SizedBox(height: 12),
          PrimaryButton(
              label: 'Show my match',
              icon: Icons.auto_awesome_rounded,
              onPressed: () => setState(() => _showResult = true)),
          if (_showResult) ...[
            const SizedBox(height: 22),
            Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: lilac, borderRadius: BorderRadius.circular(16)),
                child: const Row(children: [
                  Icon(Icons.lightbulb_outline_rounded, color: purple),
                  SizedBox(width: 9),
                  Expanded(
                      child: Text(
                          'Your closest alignment based on the three issues you selected:',
                          style: TextStyle(
                              color: ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w700)))
                ])),
            const SizedBox(height: 12),
            for (final c in ranked)
              Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: CandidateCard(candidate: c, matchPercent: _score(c)))
          ],
          const SizedBox(height: 12),
          const Center(
              child: Text('Only you can decide how to vote.',
                  style: TextStyle(color: Color(0xFF817B8A), fontSize: 12)))
        ]);
  }

  int _score(Candidate candidate) {
    final sum = issueLabels.keys.fold<int>(
        0,
        (total, key) =>
            total +
            (5 - (_answers[key]! - (candidate.positions[key] ?? 3)).abs()));
    return (sum / 15 * 100).round();
  }
}

class _IssueQuestion extends StatelessWidget {
  const _IssueQuestion(
      {required this.label, required this.value, required this.onChanged});
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 10),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFECE9F1)),
          borderRadius: BorderRadius.circular(17)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: ink, fontWeight: FontWeight.w700, fontSize: 13)),
        Row(children: [
          const Text('Less',
              style: TextStyle(color: Color(0xFF928D9B), fontSize: 10)),
          Expanded(
              child: Slider(
                  value: value.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  activeColor: purple,
                  onChanged: (v) => onChanged(v.round()))),
          const Text('More',
              style: TextStyle(color: Color(0xFF928D9B), fontSize: 10))
        ]),
        Align(
            alignment: Alignment.centerRight,
            child: Text('$value / 5 priority',
                style: const TextStyle(
                    color: purple, fontWeight: FontWeight.w700, fontSize: 10)))
      ]));
}
