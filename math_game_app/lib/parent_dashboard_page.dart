// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_constants.dart';

class ParentDashboardPage extends StatefulWidget {
  const ParentDashboardPage({super.key});

  @override
  State<ParentDashboardPage> createState() =>
      _ParentDashboardPageState();
}

class _ParentDashboardPageState
    extends State<ParentDashboardPage> {

  bool isLoading = true;

  List children = [];

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  // ============================================================
  // LOAD DASHBOARD
  // ============================================================
  Future<void> loadDashboard() async {

    try {

      final prefs =
          await SharedPreferences.getInstance();

      final parentId =
          prefs.getInt('parent_id');

      final response = await http.get(
        Uri.parse(
          "${ApiConstants.baseUrl}/parent-dashboard/$parentId",
        ),
      );

      print(response.body);

      if (response.statusCode == 200) {

        final data =
            jsonDecode(response.body);

        setState(() {

          children = data['children'];
        });
      }

    } catch (e) {

      print(e);

    } finally {

      setState(() {

        isLoading = false;
      });
    }
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF4F7FB),

      appBar: AppBar(

        backgroundColor: Colors.white,

        elevation: 0,

        centerTitle: true,

        title: const Text(

          "Parent Dashboard",

          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : children.isEmpty

              ? const Center(
                  child: Text(
                    "No children linked",
                  ),
                )

              : ListView.builder(

                  padding:
                      const EdgeInsets.all(16),

                  itemCount: children.length,

                  itemBuilder:
                      (context, index) {

                    final child =
                        children[index];

                    final double avgScore =
                        double.parse(
                      child['average_score']
                          .toString(),
                    );

                    final double accuracy =
                        double.parse(
                      child['accuracy_rate']
                          .toString(),
                    );

                    final double stars =
                        double.parse(
                      child['total_stars']
                          .toString(),
                    );

                    return Container(

                      margin:
                          const EdgeInsets.only(
                        bottom: 24,
                      ),

                      padding:
                          const EdgeInsets.all(
                        20,
                      ),

                      decoration: BoxDecoration(

                        color: Colors.white,

                        borderRadius:
                            BorderRadius.circular(
                          28,
                        ),

                        boxShadow: [

                          BoxShadow(
                            color: Colors.black
                                .withOpacity(0.05),
                            blurRadius: 12,
                            offset:
                                const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          // =================================================
                          // HEADER
                          // =================================================
                          Row(

                            children: [

                              Container(

                                width: 65,
                                height: 65,

                                decoration:
                                    BoxDecoration(

                                  color:
                                      Colors.blue,

                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    20,
                                  ),
                                ),

                                child: const Icon(

                                  Icons.person,

                                  color:
                                      Colors.white,

                                  size: 34,
                                ),
                              ),

                              const SizedBox(
                                width: 16,
                              ),

                              Expanded(

                                child: Column(

                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Text(

                                      child[
                                          'username'],

                                      style:
                                          const TextStyle(

                                        fontSize:
                                            24,

                                        fontWeight:
                                            FontWeight
                                                .bold,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 5,
                                    ),

                                    Text(

                                      "Favorite Game: ${child['favorite_game']}",

                                      style:
                                          TextStyle(

                                        color:
                                            Colors.grey[
                                                700],

                                        fontSize:
                                            15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 25,
                          ),

                          // =================================================
                          // STATS
                          // =================================================
                          Row(

                            children: [

                              Expanded(

                                child: _buildCard(

                                  title:
                                      "Games",

                                  value:
                                      child[
                                              'total_games']
                                          .toString(),

                                  icon:
                                      Icons.sports_esports,

                                  color:
                                      Colors.blue,
                                ),
                              ),

                              const SizedBox(
                                width: 12,
                              ),

                              Expanded(

                                child: _buildCard(

                                  title:
                                      "Stars",

                                  value:
                                      child[
                                              'total_stars']
                                          .toString(),

                                  icon:
                                      Icons.star,

                                  color:
                                      Colors.orange,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          Row(

                            children: [

                              Expanded(

                                child: _buildCard(

                                  title:
                                      "Avg Score",

                                  value:
                                      "${child['average_score']}%",

                                  icon:
                                      Icons.bar_chart,

                                  color:
                                      Colors.green,
                                ),
                              ),

                              const SizedBox(
                                width: 12,
                              ),

                              Expanded(

                                child: _buildCard(

                                  title:
                                      "Accuracy",

                                  value:
                                      "${child['accuracy_rate']}%",

                                  icon:
                                      Icons.track_changes,

                                  color:
                                      Colors.purple,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 30,
                          ),
                          _buildCard(

                              title: "Mistakes",

                              value:
                                  child['total_mistakes']
                                      .toString(),

                              icon: Icons.close,

                              color: Colors.red,
                            ),

                            const SizedBox(
                              height: 30,
                            ),

                          // =================================================
                          // PROGRESS TITLE
                          // =================================================
                          const Text(

                            "Progress Evolution",

                            style: TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          // =================================================
                          // LINE CHART
                          // =================================================
                          SizedBox(

                            height: 230,

                            child: LineChart(

                              LineChartData(

                                minY: 0,
                                maxY: 100,

                                gridData:
                                    FlGridData(

                                  show: true,

                                  horizontalInterval:
                                      20,
                                ),

                                borderData:
                                    FlBorderData(
                                  show: false,
                                ),

                                titlesData:
                                    FlTitlesData(

                                  leftTitles:
                                      AxisTitles(

                                    sideTitles:
                                        SideTitles(

                                      showTitles:
                                          true,

                                      reservedSize:
                                          35,
                                    ),
                                  ),

                                  bottomTitles:
                                      AxisTitles(

                                    sideTitles:
                                        SideTitles(

                                      showTitles:
                                          true,

                                      getTitlesWidget:
                                          (value,
                                              meta) {

                                        switch (
                                            value
                                                .toInt()) {

                                          case 0:
                                            return const Text(
                                                "1");

                                          case 1:
                                            return const Text(
                                                "2");

                                          case 2:
                                            return const Text(
                                                "3");

                                          case 3:
                                            return const Text(
                                                "4");

                                          case 4:
                                            return const Text(
                                                "Now");
                                        }

                                        return const Text(
                                            "");
                                      },
                                    ),
                                  ),

                                  rightTitles:
                                      const AxisTitles(

                                    sideTitles:
                                        SideTitles(
                                      showTitles:
                                          false,
                                    ),
                                  ),

                                  topTitles:
                                      const AxisTitles(

                                    sideTitles:
                                        SideTitles(
                                      showTitles:
                                          false,
                                    ),
                                  ),
                                ),

                                lineBarsData: [

                                  LineChartBarData(

                                    isCurved: true,

                                    barWidth: 5,

                                    color:
                                        Colors.blue,

                                    belowBarData:
                                        BarAreaData(

                                      show: true,

                                      color: Colors
                                          .blue
                                          .withOpacity(
                                              0.15),
                                    ),

                                    dotData:
                                        const FlDotData(
                                      show: true,
                                    ),

                                    spots: [

                                      FlSpot(
                                          0,
                                          avgScore -
                                              35),

                                      FlSpot(
                                          1,
                                          avgScore -
                                              20),

                                      FlSpot(
                                          2,
                                          avgScore -
                                              10),

                                      FlSpot(
                                          3,
                                          avgScore -
                                              5),

                                      FlSpot(
                                          4,
                                          avgScore),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 35,
                          ),

                          // =================================================
                          // PIE CHART TITLE
                          // =================================================
                          const Text(

                            "Performance Ratio",

                            style: TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          // =================================================
                          // PIE CHART
                          // =================================================
                          SizedBox(

                            height: 250,

                            child: PieChart(

                              PieChartData(

                                centerSpaceRadius:
                                    50,

                                sectionsSpace: 4,

                                sections: [

                                  PieChartSectionData(

                                    value: accuracy,

                                    color:
                                        Colors.green,

                                    radius: 70,

                                    title:
                                        "${accuracy.toInt()}%",

                                    titleStyle:
                                        const TextStyle(

                                      color:
                                          Colors.white,

                                      fontWeight:
                                          FontWeight
                                              .bold,

                                      fontSize: 18,
                                    ),
                                  ),

                                  PieChartSectionData(

                                    value:
                                        100 -
                                            accuracy,

                                    color:
                                        Colors.red,

                                    radius: 60,

                                    title:
                                        "${(100 - accuracy).toInt()}%",

                                    titleStyle:
                                        const TextStyle(

                                      color:
                                          Colors.white,

                                      fontWeight:
                                          FontWeight
                                              .bold,

                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          Row(

                            mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceEvenly,

                            children: [

                              _legend(
                                Colors.green,
                                "Success",
                              ),

                              _legend(
                                Colors.red,
                                "Mistakes",
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 35,
                          ),

                          // =================================================
                          // BAR CHART TITLE
                          // =================================================
                          const Text(

                            "Global Statistics",

                            style: TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          // =================================================
                          // BAR CHART
                          // =================================================
                          SizedBox(

                            height: 260,

                            child: BarChart(

                              BarChartData(

                                maxY: 100,

                                alignment:
                                    BarChartAlignment
                                        .spaceAround,

                                borderData:
                                    FlBorderData(
                                  show: false,
                                ),

                                gridData:
                                    FlGridData(

                                  show: true,

                                  horizontalInterval:
                                      20,
                                ),

                                titlesData:
                                    FlTitlesData(

                                  topTitles:
                                      const AxisTitles(

                                    sideTitles:
                                        SideTitles(
                                      showTitles:
                                          false,
                                    ),
                                  ),

                                  rightTitles:
                                      const AxisTitles(

                                    sideTitles:
                                        SideTitles(
                                      showTitles:
                                          false,
                                    ),
                                  ),

                                  bottomTitles:
                                      AxisTitles(

                                    sideTitles:
                                        SideTitles(

                                      showTitles:
                                          true,

                                      getTitlesWidget:
                                          (value,
                                              meta) {

                                        switch (
                                            value
                                                .toInt()) {

                                          case 0:
                                            return const Padding(
                                              padding:
                                                  EdgeInsets.only(
                                                      top:
                                                          8),
                                              child:
                                                  Text(
                                                "Score",
                                              ),
                                            );

                                          case 1:
                                            return const Padding(
                                              padding:
                                                  EdgeInsets.only(
                                                      top:
                                                          8),
                                              child:
                                                  Text(
                                                "Accuracy",
                                              ),
                                            );

                                          case 2:
                                            return const Padding(
                                              padding:
                                                  EdgeInsets.only(
                                                      top:
                                                          8),
                                              child:
                                                  Text(
                                                "Stars",
                                              ),
                                            );
                                        }

                                        return const Text(
                                            "");
                                      },
                                    ),
                                  ),
                                ),

                                barGroups: [

                                  BarChartGroupData(

                                    x: 0,

                                    barRods: [

                                      BarChartRodData(

                                        toY:
                                            avgScore,

                                        width: 28,

                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          8,
                                        ),

                                        color:
                                            Colors.blue,
                                      ),
                                    ],
                                  ),

                                  BarChartGroupData(

                                    x: 1,

                                    barRods: [

                                      BarChartRodData(

                                        toY:
                                            accuracy,

                                        width: 28,

                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          8,
                                        ),

                                        color:
                                            Colors.green,
                                      ),
                                    ],
                                  ),

                                  BarChartGroupData(

                                    x: 2,

                                    barRods: [

                                      BarChartRodData(

                                        toY:
                                            stars > 100
                                                ? 100
                                                : stars,

                                        width: 28,

                                        borderRadius:
                                            BorderRadius
                                                .circular(
                                          8,
                                        ),

                                        color:
                                            Colors.orange,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  // ============================================================
  // CARD
  // ============================================================
  Widget _buildCard({

    required String title,
    required String value,
    required IconData icon,
    required Color color,

  }) {

    return Container(

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color:
            color.withOpacity(0.1),

        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Column(

        children: [

          Container(

            padding:
                const EdgeInsets.all(10),

            decoration: BoxDecoration(

              color: color,

              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),

            child: Icon(

              icon,

              color: Colors.white,

              size: 28,
            ),
          ),

          const SizedBox(
            height: 14,
          ),

          Text(

            value,

            style: const TextStyle(

              fontSize: 24,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(

            title,

            style: TextStyle(
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LEGEND
  // ============================================================
  Widget _legend(
    Color color,
    String text,
  ) {

    return Row(

      children: [

        Container(

          width: 16,
          height: 16,

          decoration: BoxDecoration(

            color: color,

            borderRadius:
                BorderRadius.circular(4),
          ),
        ),

        const SizedBox(
          width: 8,
        ),

        Text(
          text,
        ),
      ],
    );
  }
}